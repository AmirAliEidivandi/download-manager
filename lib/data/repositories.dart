import 'package:drift/drift.dart';

import '../domain/app_settings.dart';
import '../domain/download_status.dart';
import '../domain/download_task.dart';
import 'database.dart';

class TaskRepository {
  TaskRepository(this._database);

  final AppDatabase _database;

  Future<List<DownloadTask>> all() async {
    final rows = await _database.select(_database.downloadTasks).get();
    return rows.map(_toTask).toList();
  }

  Future<void> upsert(DownloadTask task) => upsertAll([task]);

  Future<void> upsertAll(Iterable<DownloadTask> tasks) async {
    await _database.batch((batch) {
      batch.insertAllOnConflictUpdate(
        _database.downloadTasks,
        [for (final task in tasks) _companion(task)],
      );
    });
  }

  Future<void> delete(String id) {
    return (_database.delete(_database.downloadTasks)
          ..where((row) => row.id.equals(id)))
        .go();
  }

  DownloadTask _toTask(TaskRow row) {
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
    final row = await (_database.select(_database.settingsEntries)
          ..where((entry) => entry.id.equals(1)))
        .getSingleOrNull();
    if (row == null) {
      return const AppSettings(
        maxConcurrent: AppSettings.defaultMaxConcurrent,
        saveLocator: null,
        saveLabel: null,
      );
    }
    return AppSettings(
      maxConcurrent: clampConcurrent(row.maxConcurrent),
      saveLocator: row.saveLocator,
      saveLabel: row.saveLabel,
    );
  }

  Future<void> save(AppSettings settings) {
    return _database.into(_database.settingsEntries).insertOnConflictUpdate(
      SettingsEntriesCompanion.insert(
        id: const Value(1),
        maxConcurrent: Value(clampConcurrent(settings.maxConcurrent)),
        saveLocator: Value(settings.saveLocator),
        saveLabel: Value(settings.saveLabel),
      ),
    );
  }
}
