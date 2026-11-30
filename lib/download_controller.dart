// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'data/repositories.dart';
import 'domain/add_candidates.dart';
import 'domain/app_settings.dart';
import 'domain/bandwidth_limiter.dart';
import 'domain/browser_token.dart';
import 'domain/byte_format.dart';
import 'domain/category.dart';
import 'domain/download_errors.dart';
import 'domain/download_segment.dart';
import 'domain/download_source.dart';
import 'domain/download_status.dart';
import 'domain/download_task.dart';
import 'domain/filename.dart';
import 'domain/queue_scheduler.dart';
import 'domain/source_links.dart';
import 'domain/speed_estimator.dart';
import 'domain/transfer_time.dart';
import 'domain/url_parser.dart';
import 'engine/download_destination.dart';
import 'engine/http_download_engine.dart';
import 'engine/torrent_downloader.dart';
import 'engine/youtube_resolver.dart';
import 'platform/browser_bridge.dart';
import 'platform/storage_gateway.dart';
import 'ui/strings.dart';

enum _StopReason { none, pause, cancel, quit }

class _Job {
  _StopReason reason = _StopReason.none;
  late final Future<void> done;
}

class DownloadController extends ChangeNotifier {
  DownloadController({
    required TaskRepository tasks,
    required SettingsRepository settingsRepository,
    required StorageGateway storage,
    HttpDownloadEngine? engine,
    QueueScheduler? scheduler,
    Uuid? uuid,
    bool listenForBrowser = false,
    YoutubeResolver? youtube,
    TorrentDownloader? torrents,
    bool? torrentEnabled,
  }) : _tasks = tasks,
       _settingsRepository = settingsRepository,
       _storage = storage,
       _engine = engine ?? HttpDownloadEngine(),
       _scheduler = scheduler ?? QueueScheduler(),
       _uuid = uuid ?? const Uuid(),
       _youtube = youtube ?? ExplodeYoutubeResolver(),
       _torrents = torrents,
       torrentEnabled = torrentEnabled ?? torrents != null {
    if (listenForBrowser) {
      _bridge = BrowserBridge(onUrl: addUrls);
    }
  }

  final TaskRepository _tasks;
  final SettingsRepository _settingsRepository;
  final StorageGateway _storage;
  final HttpDownloadEngine _engine;
  final QueueScheduler _scheduler;
  final Uuid _uuid;
  BrowserBridge? _bridge;
  final YoutubeResolver _youtube;
  final TorrentDownloader? _torrents;
  final bool torrentEnabled;
  final SpeedEstimator _speed = SpeedEstimator();
  final BandwidthLimiter bandwidth = BandwidthLimiter();
  final Map<String, _Job> _jobs = {};

  List<DownloadTask> tasks = [];
  List<DownloadCategory> categories = const [
    DownloadCategory(
      id: defaultCategoryId,
      name: defaultCategoryName,
      sortOrder: 0,
    ),
  ];
  AppSettings settings = const AppSettings(
    maxConcurrent: AppSettings.defaultMaxConcurrent,
    saveLocator: null,
    saveLabel: null,
  );
  SaveLocation? location;
  Timer? _saveTimer;
  final Set<String> _dirty = {};

  bool get hasActiveDownload =>
      tasks.any((task) => task.status == DownloadStatus.downloading);

  AppCopy get copy => AppCopy(settings.language);

  String categoryName(String id) {
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return defaultCategoryName;
  }

  bool get browserListening => _bridge?.listening ?? false;

  bool get browserBindFailed => _bridge?.bindFailed ?? false;

  Future<void> syncPlatform() => _syncForeground();

  double? speedOf(String id) => _speed.bytesPerSecond(id, DateTime.now());

  String progressLabel(DownloadTask task) {
    return formatProgress(
      task.bytesReceived,
      task.totalBytes,
      language: settings.language,
    );
  }

  String? speedLabel(String id) {
    if (_find(id)?.status != DownloadStatus.downloading) return null;
    final speed = speedOf(id);
    if (speed == null || speed <= 0) return null;
    return formatSpeed(speed, language: settings.language);
  }

  String? totalSpeedLabel() {
    final active = tasks.where(
      (task) => task.status == DownloadStatus.downloading,
    );
    if (active.isEmpty) return null;
    var sum = 0.0;
    for (final task in active) {
      final speed = speedOf(task.id);
      if (speed == null || speed <= 0) continue;
      sum += speed;
    }
    if (sum <= 0) return copy.estimating;
    return formatSpeed(sum, language: settings.language);
  }

  String? timeLabel(DownloadTask task) {
    if (task.status == DownloadStatus.downloading) {
      return copy.remainingLine(
        predictedRemaining(
          bytesReceived: task.bytesReceived,
          totalBytes: task.totalBytes,
          bytesPerSecond: speedOf(task.id),
        ),
      );
    }
    if (task.status != DownloadStatus.completed) return null;
    final end = task.completedAt;
    if (end == null) return null;
    final start = task.startedAt ?? task.createdAt;
    var took = end.difference(start);
    if (took.isNegative) took = Duration.zero;
    return copy.finishedLine(end, took);
  }

  Future<void> init() async {
    await _tasks.ensureDefaultCategory();
    tasks = await _tasks.all();
    categories = await _tasks.categories();
    settings = await _settingsRepository.load();
    bandwidth.limitKbps = settings.speedLimitKbps;
    if (Platform.isWindows && settings.browserToken.isEmpty) {
      settings = settings.copyWith(browserToken: generateBrowserToken());
      await _settingsRepository.save(settings);
    }
    location = await _resolveLocation();
    final plan = _scheduler.reconcileStartup(
      tasks,
      settings.maxConcurrent,
      DateTime.now(),
    );
    await _apply(plan);
    await _bridge?.sync(settings);
  }

  Future<int> addUrls(List<String> urls, {String? categoryId}) async {
    final save = await _resolveLocation();
    final now = DateTime.now();
    final created = <DownloadTask>[];
    final category = _knownCategory(categoryId);
    var queueOrder = _nextQueueOrder();
    for (final raw in urls) {
      final videoId = youtubeVideoId(raw);
      final hash = infoHashOf(raw);
      if (videoId == null && hash == null && !isHttpUrl(raw)) continue;
      if (hash != null && !torrentEnabled) continue;
      final url = videoId == null ? raw.trim() : canonicalYouTubeUrl(videoId);
      if (urlIsBlocked(url, tasks)) continue;
      final source = hash != null
          ? DownloadSource.torrent
          : videoId != null
          ? DownloadSource.youtube
          : DownloadSource.http;
      final id = _uuid.v4();
      final desired = switch (source) {
        DownloadSource.youtube => youtubePlaceholderName(videoId!),
        DownloadSource.torrent => torrentPlaceholderName(url, id),
        DownloadSource.http => resolveFileName(url: url, id: id),
      };
      final name = source == DownloadSource.torrent
          ? desired
          : await _uniqueName(save.locator, desired, ignoreId: id);
      final createdAt = now.add(Duration(microseconds: created.length));
      final task = DownloadTask(
        id: id,
        url: url,
        fileName: name,
        directory: save.locator,
        status: DownloadStatus.queued,
        bytesReceived: 0,
        totalBytes: null,
        etag: null,
        lastModified: null,
        resumable: source != DownloadSource.http,
        errorMessage: null,
        createdAt: createdAt,
        updatedAt: createdAt,
        categoryId: category,
        queueOrder: queueOrder,
        source: source,
      );
      queueOrder += 1;
      created.add(task);
      tasks = [...tasks, task];
    }
    if (created.isEmpty) return 0;
    await _tasks.upsertAll(created);
    final plan = _scheduler.fill(tasks, settings.maxConcurrent, DateTime.now());
    await _apply(plan);
    return created.length;
  }

  Future<String?> addTorrentFile(String path, {String? categoryId}) async {
    final downloader = _torrents;
    if (!torrentEnabled || downloader == null) {
      return DownloadErrors.torrentUnsupported;
    }
    final TorrentFileSummary summary;
    try {
      summary = await downloader.readTorrentFile(path);
    } on Object {
      return DownloadErrors.invalidTorrent;
    }
    final magnet = 'magnet:?xt=urn:btih:${summary.infohashHex}';
    if (urlIsBlocked(magnet, tasks)) return Fa.alreadyQueued;
    final save = await _resolveLocation();
    final id = _uuid.v4();
    try {
      await downloader.keepTorrentFile(taskId: id, sourcePath: path);
    } on Object {
      return DownloadErrors.torrent;
    }
    final cleaned = sanitizeFileName(summary.name);
    final now = DateTime.now();
    final task = DownloadTask(
      id: id,
      url: magnet,
      fileName: cleaned.isEmpty ? summary.infohashHex : cleaned,
      directory: save.locator,
      status: DownloadStatus.queued,
      bytesReceived: 0,
      totalBytes: summary.totalBytes > 0 ? summary.totalBytes : null,
      etag: null,
      lastModified: null,
      resumable: true,
      errorMessage: null,
      createdAt: now,
      updatedAt: now,
      source: DownloadSource.torrent,
      categoryId: _knownCategory(categoryId),
      queueOrder: _nextQueueOrder(),
    );
    tasks = [...tasks, task];
    await _tasks.upsert(task);
    final plan = _scheduler.fill(tasks, settings.maxConcurrent, DateTime.now());
    await _apply(plan);
    return null;
  }

  Future<void> pause(String id) async {
    _jobs[id]?.reason = _StopReason.pause;
    final plan = _scheduler.pause(
      tasks,
      id,
      settings.maxConcurrent,
      DateTime.now(),
    );
    await _apply(plan);
  }

  Future<void> resume(String id) async {
    final plan = _scheduler.resume(
      tasks,
      id,
      settings.maxConcurrent,
      DateTime.now(),
    );
    await _apply(plan);
  }

  Future<void> retry(String id) async {
    final plan = _scheduler.retry(
      tasks,
      id,
      settings.maxConcurrent,
      DateTime.now(),
    );
    await _apply(plan);
  }

  Future<void> cancel(String id) async {
    final task = _find(id);
    final job = _jobs[id];
    if (job != null) job.reason = _StopReason.cancel;
    final plan = _scheduler.cancel(
      tasks,
      id,
      settings.maxConcurrent,
      DateTime.now(),
    );
    tasks = plan.tasks;
    await _tasks.delete(id);
    notifyListeners();
    await job?.done;
    if (task != null) {
      if (task.source == DownloadSource.torrent) {
        await _discardTorrent(task, deleteFiles: true);
      } else {
        await _storage.deletePartial(task.directory, task.fileName);
      }
    }
    for (final startId in plan.toStart) {
      unawaited(_start(startId));
    }
  }

  Future<void> deleteCompleted(String id, {required bool deleteFile}) async {
    final task = _find(id);
    if (task == null) return;
    tasks = tasks.where((item) => item.id != id).toList();
    await _tasks.delete(id);
    if (task.source == DownloadSource.torrent) {
      await _discardTorrent(task, deleteFiles: deleteFile);
    } else if (deleteFile) {
      await _storage.deleteFile(task.directory, task.fileName);
    }
    notifyListeners();
  }

  Future<void> openTask(DownloadTask task) {
    return _storage.openFile(task.directory, task.fileName);
  }

  Future<void> showTask(DownloadTask task) {
    return _storage.showInFolder(task.directory, task.fileName);
  }

  Future<void> changeSaveLocation() async {
    final picked = await _storage.pickLocation();
    if (picked == null) return;
    settings = settings.copyWith(
      saveLocator: picked.locator,
      saveLabel: picked.label,
    );
    location = picked;
    await _settingsRepository.save(settings);
    notifyListeners();
  }

  Future<void> setMaxConcurrent(int value) async {
    settings = settings.copyWith(maxConcurrent: clampConcurrent(value));
    await _settingsRepository.save(settings);
    final plan = _scheduler.fill(tasks, settings.maxConcurrent, DateTime.now());
    await _apply(plan);
  }

  Future<void> setConnectionsPerFile(int value) async {
    settings = settings.copyWith(connectionsPerFile: clampConnections(value));
    await _settingsRepository.save(settings);
    notifyListeners();
  }

  Future<void> setSpeedLimitKbps(int value) async {
    final limit = clampSpeedKbps(value);
    settings = settings.copyWith(speedLimitKbps: limit);
    bandwidth.limitKbps = limit;
    await _settingsRepository.save(settings);
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (settings.language == language) return;
    settings = settings.copyWith(language: language);
    await _settingsRepository.save(settings);
    notifyListeners();
  }

  Future<bool> addCategory(String rawName) async {
    final name = normalizeCategoryName(rawName);
    if (name == null) return false;
    if (categories.any((category) => category.name == name)) return false;
    final order =
        categories.fold<int>(
          0,
          (maxOrder, category) =>
              category.sortOrder > maxOrder ? category.sortOrder : maxOrder,
        ) +
        1;
    final added = await _tasks.insertCategory(
      DownloadCategory(id: _uuid.v4(), name: name, sortOrder: order),
    );
    if (!added) return false;
    categories = await _tasks.categories();
    notifyListeners();
    return true;
  }

  Future<bool> renameCategory(String id, String rawName) async {
    final renamed = await _tasks.renameCategory(id, rawName);
    if (!renamed) return false;
    categories = await _tasks.categories();
    notifyListeners();
    return true;
  }

  Future<bool> deleteCategory(String id) async {
    final removed = await _tasks.deleteCategory(id);
    if (!removed) return false;
    categories = await _tasks.categories();
    tasks = [
      for (final task in tasks)
        if (task.categoryId == id)
          task.copyWith(categoryId: defaultCategoryId)
        else
          task,
    ];
    notifyListeners();
    return true;
  }

  Future<void> setTaskCategory(String id, String categoryId) async {
    final task = _find(id);
    if (task == null) return;
    if (!categories.any((category) => category.id == categoryId)) return;
    if (task.categoryId == categoryId) return;
    final updated = task.copyWith(
      categoryId: categoryId,
      updatedAt: DateTime.now(),
    );
    _replace(updated);
    await _tasks.upsert(updated);
    notifyListeners();
  }

  Future<void> reorderQueued(List<String> visibleOrder) async {
    final updated = reorderQueuedTasks(tasks, visibleOrder);
    final changed = <DownloadTask>[];
    final previous = {for (final task in tasks) task.id: task.queueOrder};
    tasks = updated;
    for (final task in updated) {
      if (previous[task.id] != task.queueOrder) changed.add(task);
    }
    notifyListeners();
    if (changed.isNotEmpty) await _tasks.upsertAll(changed);
  }

  Future<void> setAcceptBrowser(bool value) async {
    settings = settings.copyWith(acceptBrowser: value);
    await _settingsRepository.save(settings);
    await _bridge?.sync(settings);
    notifyListeners();
  }

  Future<void> abortForExit() async {
    final jobs = _jobs.values.toList();
    for (final job in jobs) {
      job.reason = _StopReason.quit;
    }
    await Future.wait(jobs.map((job) => job.done));
  }

  Future<void> _apply(QueuePlan plan) async {
    final previous = {for (final task in tasks) task.id: task};
    tasks = plan.tasks;
    final changed = [
      for (final task in plan.tasks)
        if (_changed(previous[task.id], task)) task,
    ];
    if (changed.isNotEmpty) await _tasks.upsertAll(changed);
    notifyListeners();
    for (final id in plan.toStart) {
      unawaited(_start(id));
    }
  }

  Future<void> _start(String id) async {
    if (_jobs.containsKey(id)) return;
    final task = _find(id);
    if (task == null || task.status != DownloadStatus.downloading) return;
    final job = _Job();
    final completer = Completer<void>();
    job.done = completer.future;
    _jobs[id] = job;
    await _syncForeground();
    try {
      await _run(id, job);
    } finally {
      _jobs.remove(id);
      _speed.clear(id);
      if (!completer.isCompleted) completer.complete();
      await _syncForeground();
    }
  }

  Future<void> _run(String id, _Job job) async {
    final task = _find(id);
    if (task == null) return;
    final blocked = await _storage.prepareForDownload(task.directory);
    if (blocked != null) {
      await _fail(id, blocked);
      return;
    }
    final current = _find(id);
    if (current == null || job.reason != _StopReason.none) return;
    if (current.source == DownloadSource.youtube) {
      await _runYoutube(id, job);
      return;
    }
    if (current.source == DownloadSource.torrent) {
      await _runTorrent(id, job);
      return;
    }
    try {
      final result = await _engine.download(
        url: Uri.parse(current.url),
        etag: current.etag,
        lastModified: current.lastModified,
        connections: settings.connectionsPerFile,
        savedSegments: current.segments,
        limiter: bandwidth,
        partialLength: () {
          final latest = _find(id) ?? current;
          return _storage.partialLength(latest.directory, latest.fileName);
        },
        openDestination: (headers, {required bool append}) {
          return _openDestination(id, headers, append: append);
        },
        shouldStop: () => job.reason != _StopReason.none,
        onProgress: (progress) => _onProgress(id, progress),
        onSegments: (segments) => _rememberSegments(id, segments),
      );
      await _finish(id, job, result);
    } on Object {
      if (job.reason == _StopReason.none && _find(id) != null) {
        await _fail(id, DownloadErrors.network);
      }
    }
  }

  Future<void> _runYoutube(String id, _Job job) async {
    final task = _find(id);
    if (task == null) return;
    final Uri watchUrl;
    try {
      watchUrl = Uri.parse(task.url);
    } on FormatException {
      await _fail(id, DownloadErrors.youtube);
      return;
    }
    final ResolvedYoutubeVideo resolved;
    try {
      resolved = await _youtube.resolve(watchUrl);
    } on Object {
      if (job.reason == _StopReason.none && _find(id) != null) {
        await _fail(id, DownloadErrors.youtube);
      }
      return;
    }
    if (job.reason != _StopReason.none || _find(id) == null) return;
    final latest = _find(id)!;
    if (latest.bytesReceived == 0 && latest.segments.isEmpty) {
      final videoId = youtubeVideoId(latest.url) ?? latest.id;
      final desired = titledMp4Name(resolved.title, videoId);
      final name = await _uniqueName(
        latest.directory,
        desired,
        ignoreId: latest.id,
      );
      final named = latest.copyWith(
        fileName: name,
        totalBytes: resolved.totalBytes ?? latest.totalBytes,
        etag: null,
        lastModified: null,
        updatedAt: DateTime.now(),
      );
      _replace(named);
      await _tasks.upsert(named);
      notifyListeners();
    }
    try {
      final result = await _engine.download(
        url: resolved.streamUrl,
        etag: null,
        lastModified: null,
        connections: 1,
        limiter: bandwidth,
        userAgent: _youtubeUserAgent,
        extraHeaders: const {
          'referer': 'https://www.youtube.com/',
          'origin': 'https://www.youtube.com',
        },
        partialLength: () {
          final current = _find(id) ?? latest;
          return _storage.partialLength(current.directory, current.fileName);
        },
        openDestination: (headers, {required bool append}) {
          return _openDestination(id, headers, append: append);
        },
        shouldStop: () => job.reason != _StopReason.none,
        onProgress: (progress) => _onProgress(id, progress),
      );
      await _finish(id, job, result);
    } on Object {
      if (job.reason == _StopReason.none && _find(id) != null) {
        await _fail(id, DownloadErrors.youtube);
      }
    }
  }

  Future<void> _runTorrent(String id, _Job job) async {
    final task = _find(id);
    final downloader = _torrents;
    if (task == null) return;
    if (downloader == null) {
      await _fail(id, DownloadErrors.torrentUnsupported);
      return;
    }
    if (!task.directory.startsWith('path:')) {
      await _fail(id, DownloadErrors.torrentFolder);
      return;
    }
    final result = await downloader.download(
      taskId: id,
      magnetUri: task.url,
      savePath: filesystemPath(task.directory),
      shouldStop: () => job.reason != _StopReason.none,
      onSnapshot: (snapshot) => _onTorrent(id, snapshot),
    );
    await _finish(id, job, result);
  }

  void _onTorrent(String id, TorrentSnapshot snapshot) {
    final task = _find(id);
    if (task == null || task.status != DownloadStatus.downloading) return;
    final contentName = snapshot.contentName;
    if (contentName != null &&
        contentName.isNotEmpty &&
        contentName != task.fileName) {
      _replace(task.copyWith(fileName: contentName, updatedAt: DateTime.now()));
    }
    _onProgress(
      id,
      TransferProgress(
        bytesReceived: snapshot.bytesReceived,
        totalBytes: snapshot.totalBytes,
        etag: null,
        lastModified: null,
        resumable: true,
      ),
    );
  }

  Future<void> _finish(String id, _Job job, EngineResult result) async {
    if (result.completed) {
      await _complete(id, result);
      return;
    }
    if (job.reason == _StopReason.pause) {
      await _saveStopped(id, result, DownloadStatus.paused);
      return;
    }
    if (job.reason == _StopReason.quit) {
      await _saveStopped(id, result, DownloadStatus.downloading);
      return;
    }
    if (job.reason == _StopReason.cancel) return;
    if (result.errorMessage != null) {
      await _fail(id, result.errorMessage!, result: result);
    }
  }

  Future<void> _discardTorrent(
    DownloadTask task, {
    required bool deleteFiles,
  }) async {
    final savePath = task.directory.startsWith('path:')
        ? filesystemPath(task.directory)
        : '';
    await _torrents?.discard(
      taskId: task.id,
      savePath: savePath,
      contentName: task.fileName,
      deleteFiles: deleteFiles,
    );
  }

  Future<DownloadDestination> _openDestination(
    String id,
    DownloadHeaders headers, {
    required bool append,
  }) async {
    final task = _find(id);
    if (task == null) {
      throw StateError('task disappeared');
    }
    var name = task.fileName;
    if (!append &&
        task.bytesReceived == 0 &&
        task.source != DownloadSource.youtube) {
      final resolved = resolveFileName(
        contentDisposition: headers.contentDisposition,
        url: task.url,
        id: task.id,
      );
      name = await _uniqueName(task.directory, resolved, ignoreId: id);
    }
    final updated = task.copyWith(
      fileName: name,
      etag: _keepHeader(task, headers.etag, task.etag),
      lastModified: _keepHeader(task, headers.lastModified, task.lastModified),
      resumable: headers.resumable,
      totalBytes: headers.totalBytes ?? task.totalBytes,
      updatedAt: DateTime.now(),
    );
    _replace(updated);
    await _tasks.upsert(updated);
    notifyListeners();
    return _storage.destination(updated.directory, updated.fileName);
  }

  void _onProgress(String id, TransferProgress progress) {
    final task = _find(id);
    if (task == null || task.status != DownloadStatus.downloading) return;
    final updated = task.copyWith(
      bytesReceived: progress.bytesReceived,
      totalBytes: progress.totalBytes ?? task.totalBytes,
      etag: _keepHeader(task, progress.etag, task.etag),
      lastModified: _keepHeader(task, progress.lastModified, task.lastModified),
      resumable: progress.resumable,
      segments: progress.segments,
      updatedAt: DateTime.now(),
    );
    _replace(updated);
    _speed.record(id, progress.bytesReceived, DateTime.now());
    _dirty.add(id);
    _saveTimer ??= Timer(const Duration(milliseconds: 500), _flushDirty);
    notifyListeners();
  }

  Future<void> _flushDirty() async {
    _saveTimer = null;
    final ids = _dirty.toList();
    _dirty.clear();
    final pending = [
      for (final id in ids)
        if (_find(id) != null) _find(id)!,
    ];
    if (pending.isEmpty) return;
    await _tasks.upsertAll(pending);
  }

  Future<void> _complete(String id, EngineResult result) async {
    final task = _find(id);
    if (task == null) return;
    _replace(
      task.copyWith(
        bytesReceived: result.bytesReceived,
        totalBytes: result.totalBytes ?? result.bytesReceived,
        etag: _keepHeader(task, result.etag, task.etag),
        lastModified: _keepHeader(task, result.lastModified, task.lastModified),
        resumable: result.resumable,
        segments: result.segments,
        updatedAt: DateTime.now(),
      ),
    );
    final plan = _scheduler.complete(
      tasks,
      id,
      settings.maxConcurrent,
      DateTime.now(),
    );
    await _apply(plan);
  }

  Future<void> _fail(String id, String message, {EngineResult? result}) async {
    final task = _find(id);
    if (task == null) return;
    _replace(
      task.copyWith(
        bytesReceived: result?.bytesReceived ?? task.bytesReceived,
        totalBytes: result?.totalBytes ?? task.totalBytes,
        etag: _keepHeader(task, result?.etag, task.etag),
        lastModified: _keepHeader(
          task,
          result?.lastModified,
          task.lastModified,
        ),
        resumable: result?.resumable ?? task.resumable,
        segments: result?.segments ?? task.segments,
        updatedAt: DateTime.now(),
      ),
    );
    final plan = _scheduler.fail(
      tasks,
      id,
      message,
      settings.maxConcurrent,
      DateTime.now(),
    );
    await _apply(plan);
  }

  Future<void> _saveStopped(
    String id,
    EngineResult result,
    DownloadStatus status,
  ) async {
    final task = _find(id);
    if (task == null) return;
    final updated = task.copyWith(
      status: status,
      bytesReceived: result.bytesReceived,
      totalBytes: result.totalBytes ?? task.totalBytes,
      etag: _keepHeader(task, result.etag, task.etag),
      lastModified: _keepHeader(task, result.lastModified, task.lastModified),
      resumable: result.resumable,
      segments: result.segments,
      updatedAt: DateTime.now(),
    );
    _replace(updated);
    await _tasks.upsert(updated);
    notifyListeners();
  }

  String? _keepHeader(DownloadTask task, String? incoming, String? current) {
    if (task.source == DownloadSource.youtube) return null;
    return incoming ?? current;
  }

  Future<String> _uniqueName(
    String directory,
    String desired, {
    required String ignoreId,
  }) async {
    Future<bool> taken(String name) async {
      final self = _find(ignoreId);
      final ownsName =
          self != null && self.directory == directory && self.fileName == name;
      final usedByTask = tasks.any(
        (task) =>
            task.id != ignoreId &&
            task.directory == directory &&
            task.fileName == name &&
            task.status != DownloadStatus.canceled,
      );
      if (usedByTask) return true;
      if (await _storage.exists(directory, name)) return true;
      if (!ownsName && await _storage.hasPartial(directory, name)) {
        return true;
      }
      return false;
    }

    if (!await taken(desired)) return desired;
    for (var number = 2; number < 10000; number++) {
      final candidate = duplicateSuffix(desired, number);
      if (!await taken(candidate)) return candidate;
    }
    throw StateError('no free file name');
  }

  Future<void> _rememberSegments(
    String id,
    List<DownloadSegment> segments,
  ) async {
    final task = _find(id);
    if (task == null) return;
    final received = segments.fold<int>(
      0,
      (sum, segment) => sum + segment.written,
    );
    final updated = task.copyWith(
      segments: segments,
      bytesReceived: segments.isEmpty ? 0 : received,
      updatedAt: DateTime.now(),
    );
    _replace(updated);
    await _tasks.upsert(updated);
  }

  String _knownCategory(String? categoryId) {
    if (categoryId == null) return defaultCategoryId;
    for (final category in categories) {
      if (category.id == categoryId) return category.id;
    }
    return defaultCategoryId;
  }

  int _nextQueueOrder() {
    var maxOrder = -1;
    for (final task in tasks) {
      if (task.queueOrder > maxOrder) maxOrder = task.queueOrder;
    }
    return maxOrder + 1;
  }

  Future<SaveLocation> _resolveLocation() async {
    final saved = settings.saveLocator;
    if (saved != null && saved.isNotEmpty) {
      location = SaveLocation(
        locator: saved,
        label: settings.saveLabel ?? saved,
      );
      return location!;
    }
    location = await _storage.defaultLocation();
    return location!;
  }

  Future<void> _syncForeground() async {
    try {
      await _storage.setDownloadsActive(hasActiveDownload || _jobs.isNotEmpty);
    } on Object {
      // the download itself still runs if the notification cannot start
    }
  }

  DownloadTask? _find(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  void _replace(DownloadTask task) {
    tasks = [
      for (final current in tasks)
        if (current.id == task.id) task else current,
    ];
  }

  bool _changed(DownloadTask? previous, DownloadTask next) {
    if (previous == null) return true;
    return previous.status != next.status ||
        previous.bytesReceived != next.bytesReceived ||
        previous.fileName != next.fileName ||
        previous.errorMessage != next.errorMessage ||
        previous.etag != next.etag ||
        previous.lastModified != next.lastModified ||
        previous.totalBytes != next.totalBytes ||
        previous.resumable != next.resumable ||
        previous.directory != next.directory ||
        previous.categoryId != next.categoryId ||
        previous.queueOrder != next.queueOrder ||
        previous.startedAt != next.startedAt ||
        previous.completedAt != next.completedAt;
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    unawaited(_bridge?.stop());
    unawaited(_torrents?.close());
    super.dispose();
  }
}

const _youtubeUserAgent =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/96.0.4664.18 Safari/537.36';
