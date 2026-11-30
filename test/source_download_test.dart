import 'dart:async';

import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/download_errors.dart';
import 'package:download_manager/domain/download_source.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:download_manager/download_controller.dart';
import 'package:download_manager/engine/download_destination.dart';
import 'package:download_manager/engine/http_download_engine.dart';
import 'package:download_manager/engine/torrent_downloader.dart';
import 'package:download_manager/engine/youtube_resolver.dart';
import 'package:download_manager/platform/storage_gateway.dart';
import 'package:download_manager/ui/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an unresolved youtube link fails the row', () async {
    final database = AppDatabase.memory();
    final controller = DownloadController(
      tasks: TaskRepository(database),
      settingsRepository: SettingsRepository(database),
      storage: _Storage(),
      youtube: _RejectedYoutube(),
    );
    await controller.init();
    await controller.addUrls(const ['https://youtu.be/dQw4w9wgVcQ']);
    final task = await _until(
      controller,
      (task) => task.status == DownloadStatus.failed,
    );
    expect(task.source, DownloadSource.youtube);
    expect(task.url, 'https://www.youtube.com/watch?v=dQw4w9wgVcQ');
    expect(task.errorMessage, DownloadErrors.youtube);
    controller.dispose();
    await database.close();
  });

  test('torrent file joins the queue and can finish', () async {
    final database = AppDatabase.memory();
    final torrents = _Torrents();
    final controller = DownloadController(
      tasks: TaskRepository(database),
      settingsRepository: SettingsRepository(database),
      storage: _Storage(),
      torrents: torrents,
    );
    await controller.init();
    expect(await controller.addTorrentFile(r'C:\demo.torrent'), isNull);
    expect(torrents.kept, isTrue);
    await _until(
      controller,
      (task) => task.status == DownloadStatus.downloading,
    );
    expect(
      await controller.addTorrentFile(r'C:\demo-again.torrent'),
      Fa.alreadyQueued,
    );
    torrents.release();
    final task = await _until(
      controller,
      (task) => task.status == DownloadStatus.completed,
    );
    expect(task.source, DownloadSource.torrent);
    expect(task.fileName, 'نمونه');
    expect(
      task.url,
      'magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567',
    );
    expect(task.bytesReceived, 50);
    controller.dispose();
    await database.close();
  });

  test('torrent save folder must be a filesystem path', () async {
    final database = AppDatabase.memory();
    final settings = SettingsRepository(database);
    await settings.save(
      const AppSettings(
        maxConcurrent: 2,
        saveLocator: 'saf:tree',
        saveLabel: 'پوشه',
      ),
    );
    final torrents = _Torrents();
    final controller = DownloadController(
      tasks: TaskRepository(database),
      settingsRepository: settings,
      storage: _Storage(),
      torrents: torrents,
    );
    await controller.init();
    await controller.addUrls(const [
      'magnet:?xt=urn:btih:abcdefabcdefabcdefabcdefabcdefabcdefabcd',
    ]);
    final task = await _until(
      controller,
      (task) => task.status == DownloadStatus.failed,
    );
    expect(task.errorMessage, DownloadErrors.torrentFolder);
    expect(torrents.downloads, 0);
    controller.dispose();
    await database.close();
  });
}

Future<DownloadTask> _until(
  DownloadController controller,
  bool Function(DownloadTask task) match,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 2));
  while (DateTime.now().isBefore(deadline)) {
    if (controller.tasks.isNotEmpty && match(controller.tasks.single)) {
      return controller.tasks.single;
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('task did not reach the expected state');
}

class _RejectedYoutube implements YoutubeResolver {
  @override
  Future<ResolvedYoutubeVideo> resolve(Uri watchUrl) async {
    throw StateError('unavailable');
  }
}

class _Torrents implements TorrentDownloader {
  var kept = false;
  var downloads = 0;
  final Completer<void> _gate = Completer<void>();

  void release() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<TorrentFileSummary> readTorrentFile(String path) async {
    return const TorrentFileSummary(
      infohashHex: '0123456789abcdef0123456789abcdef01234567',
      name: 'نمونه',
      totalBytes: 50,
    );
  }

  @override
  Future<void> keepTorrentFile({
    required String taskId,
    required String sourcePath,
  }) async {
    kept = true;
  }

  @override
  Future<EngineResult> download({
    required String taskId,
    required String magnetUri,
    required String savePath,
    required bool Function() shouldStop,
    void Function(TorrentSnapshot snapshot)? onSnapshot,
  }) async {
    downloads++;
    await _gate.future;
    onSnapshot?.call(
      const TorrentSnapshot(
        bytesReceived: 50,
        totalBytes: 50,
        contentName: 'نمونه',
      ),
    );
    return const EngineResult(
      completed: true,
      stopped: false,
      errorMessage: null,
      bytesReceived: 50,
      totalBytes: 50,
      etag: null,
      lastModified: null,
      resumable: true,
    );
  }

  @override
  Future<void> discard({
    required String taskId,
    required String savePath,
    required String contentName,
    required bool deleteFiles,
  }) async {}

  @override
  Future<void> close() async {}
}

class _Storage extends StorageGateway {
  @override
  Future<SaveLocation> defaultLocation() async {
    return const SaveLocation(locator: 'path:C:/Downloads', label: 'Downloads');
  }

  @override
  Future<SaveLocation?> pickLocation() async => null;

  @override
  Future<String?> prepareForDownload(String locator) async => null;

  @override
  Future<bool> exists(String locator, String name) async => false;

  @override
  Future<int> partialLength(String locator, String name) async => 0;

  @override
  Future<void> deleteFile(String locator, String name) async {}

  @override
  Future<void> deletePartial(String locator, String name) async {}

  @override
  Future<void> openFile(String locator, String name) async {}

  @override
  Future<void> showInFolder(String locator, String name) async {}

  @override
  Future<DownloadDestination> destination(String locator, String name) {
    throw UnimplementedError();
  }

  @override
  Future<void> setDownloadsActive(bool active) async {}
}
