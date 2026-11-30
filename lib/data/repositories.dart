import 'dart:io';

import 'package:drift/drift.dart';

import '../domain/app_settings.dart';
import '../domain/download_segment.dart';
import '../domain/download_status.dart';
import '../domain/download_task.dart';
import 'database.dart';

class TaskRepository {
  TaskRepository(this._database);

  final AppDatabase _database;

  Future<List<DownloadTask>> all() async {
    final rows = await _database.select(_database.downloadTasks).get();
    final segmentRows = await _database
        .select(_database.downloadSegments)
        .get();
    final grouped = <String, List<DownloadSegment>>{};
    for (final row in segmentRows) {
      grouped
          .putIfAbsent(row.taskId, () => [])
          .add(
            DownloadSegment(
              index: row.segmentIndex,
              start: row.rangeStart,
              end: row.rangeEnd,
              written: row.bytesWritten,
            ),
          );
    }
    for (final segments in grouped.values) {
      segments.sort((a, b) => a.index.compareTo(b.index));
    }
    return [for (final row in rows) _toTask(row, grouped[row.id] ?? const [])];
  }

  Future<void> upsert(DownloadTask task) => upsertAll([task]);

  Future<void> upsertAll(Iterable<DownloadTask> tasks) async {
    final list = tasks.toList();
    await _database.transaction(() async {
      await _database.batch((batch) {
        batch.insertAllOnConflictUpdate(_database.downloadTasks, [
          for (final task in list) _companion(task),
        ]);
      });
      for (final task in list) {
        await (_database.delete(
          _database.downloadSegments,
        )..where((row) => row.taskId.equals(task.id))).go();
        if (task.segments.isEmpty) continue;
        await _database.batch((batch) {
          batch.insertAll(_database.downloadSegments, [
            for (final segment in task.segments)
              DownloadSegmentsCompanion.insert(
                taskId: task.id,
                segmentIndex: segment.index,
                rangeStart: segment.start,
                rangeEnd: segment.end,
                bytesWritten: Value(segment.written),
              ),
          ]);
        });
      }
    });
  }

  Future<void> delete(String id) async {
    await _database.transaction(() async {
      await (_database.delete(
        _database.downloadSegments,
      )..where((row) => row.taskId.equals(id))).go();
      await (_database.delete(
        _database.downloadTasks,
      )..where((row) => row.id.equals(id))).go();
    });
  }

  DownloadTask _toTask(TaskRow row, List<DownloadSegment> segments) {
    return DownloadTask(
      id: row.id,
      url: row.url,
      fileName: row.fileName,
      directory: row.directory,
      status: DownloadStatus.parse(row.status),
      bytesReceived: row.bytesReceived,
      totalBytes: row.totalBytes,
      etag: row.etag,
      lastModified: row.lastModified,
      resumable: row.resumable,
      errorMessage: row.errorMessage,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      segments: segments,
    );
  }

  DownloadTasksCompanion _companion(DownloadTask task) {
    return DownloadTasksCompanion.insert(
      id: task.id,
      url: task.url,
      fileName: task.fileName,
      directory: task.directory,
      status: task.status.name,
      bytesReceived: Value(task.bytesReceived),
      totalBytes: Value(task.totalBytes),
      etag: Value(task.etag),
      lastModified: Value(task.lastModified),
      resumable: Value(task.resumable),
      errorMessage: Value(task.errorMessage),
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }
}

class SettingsRepository {
  SettingsRepository(this._database);

  final AppDatabase _database;

  Future<AppSettings> load() async {
    final row = await (_database.select(
      _database.settingsEntries,
    )..where((entry) => entry.id.equals(1))).getSingleOrNull();
    final windows = Platform.isWindows;
    if (row == null) {
      return AppSettings(
        maxConcurrent: AppSettings.defaultMaxConcurrent,
        connectionsPerFile: AppSettings.defaultConnectionsPerFile,
        saveLocator: null,
        saveLabel: null,
        acceptBrowser: resolveAcceptBrowser(null, windows: windows),
      );
    }
    return AppSettings(
      maxConcurrent: clampConcurrent(row.maxConcurrent),
      connectionsPerFile: clampConnections(row.connectionsPerFile),
      saveLocator: row.saveLocator,
      saveLabel: row.saveLabel,
      acceptBrowser: resolveAcceptBrowser(row.acceptBrowser, windows: windows),
      browserToken: row.browserToken ?? '',
    );
  }

  Future<void> save(AppSettings settings) {
    return _database
        .into(_database.settingsEntries)
        .insertOnConflictUpdate(
          SettingsEntriesCompanion.insert(
            id: const Value(1),
            maxConcurrent: Value(clampConcurrent(settings.maxConcurrent)),
            connectionsPerFile: Value(
              clampConnections(settings.connectionsPerFile),
            ),
            saveLocator: Value(settings.saveLocator),
            saveLabel: Value(settings.saveLabel),
            acceptBrowser: Value(settings.acceptBrowser),
            browserToken: Value(
              settings.browserToken.isEmpty ? null : settings.browserToken,
            ),
          ),
        );
  }
}
