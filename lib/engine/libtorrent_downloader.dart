import 'dart:io';

import 'package:libtorrent_dart/libtorrent_dart.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/download_errors.dart';
import 'http_download_engine.dart';
import 'torrent_downloader.dart';

class LibtorrentDownloader implements TorrentDownloader {
  Session? _session;
  final Map<String, TorrentHandle> _handles = {};

  @override
  Future<TorrentFileSummary> readTorrentFile(String path) async {
    final info = loadTorrentFile(path);
    final hash = info.infohashHex.trim().toLowerCase();
    if (hash.isEmpty) {
      throw StateError('torrent has no infohash');
    }
    return TorrentFileSummary(
      infohashHex: hash,
      name: info.name,
      totalBytes: info.totalSize,
    );
  }

  @override
  Future<void> keepTorrentFile({
    required String taskId,
    required String sourcePath,
  }) async {
    final destination = await _metaFile(taskId);
    await destination.parent.create(recursive: true);
    await File(sourcePath).copy(destination.path);
  }

  @override
  Future<EngineResult> download({
    required String taskId,
    required String magnetUri,
    required String savePath,
    required bool Function() shouldStop,
    void Function(TorrentSnapshot snapshot)? onSnapshot,
  }) async {
    var received = 0;
    int? total;
    try {
      final handle = await _attach(taskId, magnetUri, savePath);
      while (true) {
        if (shouldStop()) {
          _pause(handle);
          return _stopped(received, total);
        }
        final status = handle.getStatus();
        received = status.totalWantedDone;
        total = status.totalWanted > 0 ? status.totalWanted : null;
        onSnapshot?.call(
          TorrentSnapshot(
            bytesReceived: received,
            totalBytes: total,
            contentName: _contentName(handle),
          ),
        );
        if (status.error.isNotEmpty) {
          _pause(handle);
          return _failed(received, total);
        }
        if (status.state == LibtorrentTorrentState.finished ||
            status.state == LibtorrentTorrentState.seeding) {
          _handles.remove(taskId);
          try {
            handle.cancel(deleteFiles: false);
          } on Object {
            _pause(handle);
          }
          final done = total ?? received;
          return EngineResult(
            completed: true,
            stopped: false,
            errorMessage: null,
            bytesReceived: done,
            totalBytes: done,
            etag: null,
            lastModified: null,
            resumable: true,
          );
        }
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    } on Object {
      return _failed(received, total);
    }
  }

  @override
  Future<void> discard({
    required String taskId,
    required String savePath,
    required String contentName,
    required bool deleteFiles,
  }) async {
    final handle = _handles.remove(taskId);
    if (handle != null) {
      try {
        handle.cancel(deleteFiles: deleteFiles, deletePartfile: true);
      } on Object {
        if (deleteFiles) {
          await _deleteContent(savePath, contentName);
        }
      }
    } else if (deleteFiles) {
      await _deleteContent(savePath, contentName);
    }
    final meta = await _metaFile(taskId);
    if (await meta.exists()) await meta.delete();
  }

  @override
  Future<void> close() async {
    final session = _session;
    _session = null;
    _handles.clear();
    session?.close();
  }

  Future<TorrentHandle> _attach(
    String taskId,
    String magnetUri,
    String savePath,
  ) async {
    final existing = _handles[taskId];
    if (existing != null) {
      existing.unsetFlags(LibtorrentTorrentFlags.autoManaged);
      existing.resume();
      return existing;
    }
    final session = _session ??= _openSession();
    final meta = await _metaFile(taskId);
    final handle = await meta.exists()
        ? session.addTorrentFile(torrentPath: meta.path, savePath: savePath)
        : session.addMagnet(magnetUri: magnetUri, savePath: savePath);
    handle.unsetFlags(LibtorrentTorrentFlags.autoManaged);
    handle.resume();
    _handles[taskId] = handle;
    return handle;
  }

  Session _openSession() {
    final session = createSession();
    try {
      session.setActiveDownloads(64);
      session.setActiveLimit(64);
    } on Object {
      // the app queue still limits how many torrents start
    }
    return session;
  }

  String? _contentName(TorrentHandle handle) {
    try {
      final files = handle.getFiles();
      if (files.isEmpty) return null;
      final first = files.first.path;
      if (first.isEmpty) return null;
      final parts = first.split(RegExp(r'[\\/]'));
      if (files.length == 1) {
        final name = parts.last;
        return name.isEmpty ? null : name;
      }
      final folder = parts.first;
      return folder.isEmpty ? null : folder;
    } on Object {
      return null;
    }
  }

  void _pause(TorrentHandle handle) {
    try {
      handle.unsetFlags(LibtorrentTorrentFlags.autoManaged);
      handle.pause();
    } on Object {
      // the caller still records the stopped bytes
    }
  }

  EngineResult _stopped(int received, int? total) {
    return EngineResult(
      completed: false,
      stopped: true,
      errorMessage: null,
      bytesReceived: received,
      totalBytes: total,
      etag: null,
      lastModified: null,
      resumable: true,
    );
  }

  EngineResult _failed(int received, int? total) {
    return EngineResult(
      completed: false,
      stopped: false,
      errorMessage: DownloadErrors.torrent,
      bytesReceived: received,
      totalBytes: total,
      etag: null,
      lastModified: null,
      resumable: true,
    );
  }

  Future<void> _deleteContent(String savePath, String contentName) async {
    if (savePath.isEmpty || !_safeName(contentName)) return;
    final target = p.join(savePath, contentName);
    final file = File(target);
    final directory = Directory(target);
    if (await file.exists()) await file.delete();
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  bool _safeName(String name) {
    if (name.isEmpty || name == '.' || name == '..') return false;
    return !name.contains('/') && !name.contains(r'\');
  }

  Future<File> _metaFile(String taskId) async {
    final support = await getApplicationSupportDirectory();
    return File(p.join(support.path, 'torrent-meta', '$taskId.torrent'));
  }
}
