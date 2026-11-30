import 'dart:io';

import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/category.dart';
import 'package:download_manager/domain/browser_token.dart';
import 'package:download_manager/domain/download_segment.dart';
import 'package:download_manager/domain/download_source.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'tasks and settings survive a new repository on the same database',
    () async {
      final database = AppDatabase.memory();
      final tasks = TaskRepository(database);
      final settings = SettingsRepository(database);
      final created = DateTime.utc(2026, 11, 29, 8);
      await tasks.upsert(
        DownloadTask(
          id: 'task-1',
          url: 'https://example.com/a.zip',
          fileName: 'a.zip',
          directory: 'path:C:/Downloads',
          status: DownloadStatus.paused,
          bytesReceived: 42,
          totalBytes: 100,
          etag: '"e"',
          lastModified: 'Mon, 01 Jan 2026 00:00:00 GMT',
          resumable: true,
          errorMessage: null,
          createdAt: created,
          updatedAt: created,
          segments: const [
            DownloadSegment(index: 0, start: 0, end: 50, written: 20),
            DownloadSegment(index: 1, start: 50, end: 100, written: 22),
          ],
        ),
      );
      await settings.save(
        const AppSettings(
          maxConcurrent: 2,
          connectionsPerFile: 6,
          saveLocator: 'path:D:/Files',
          saveLabel: 'D:/Files',
          speedLimitKbps: 256,
          language: AppLanguage.en,
        ),
      );

      final reloadedTasks = TaskRepository(database);
      final reloadedSettings = SettingsRepository(database);
      final stored = await reloadedTasks.all();
      final config = await reloadedSettings.load();
      expect(stored, hasLength(1));
      expect(stored.single.source, DownloadSource.http);
      expect(stored.single.status, DownloadStatus.paused);
      expect(stored.single.bytesReceived, 42);
      expect(stored.single.etag, '"e"');
      expect(stored.single.segments, const [
        DownloadSegment(index: 0, start: 0, end: 50, written: 20),
        DownloadSegment(index: 1, start: 50, end: 100, written: 22),
      ]);
      expect(config.maxConcurrent, 2);
      expect(config.connectionsPerFile, 6);
      expect(config.saveLocator, 'path:D:/Files');
      expect(config.speedLimitKbps, 256);
      expect(config.language, AppLanguage.en);
      expect(config.acceptBrowser, isFalse);
      expect(config.browserToken, isEmpty);
      await database.close();
    },
  );

  test(
    'a new database uses the platform default for browser receive',
    () async {
      final database = AppDatabase.memory();
      final settings = await SettingsRepository(database).load();
      expect(settings.acceptBrowser, Platform.isWindows);
      expect(settings.browserToken, isEmpty);
      expect(resolveAcceptBrowser(null, windows: true), isTrue);
      expect(resolveAcceptBrowser(false, windows: true), isFalse);
      expect(generateBrowserToken(), hasLength(64));
      await database.close();
    },
  );

  test(
    'categories persist and deletion returns downloads to general',
    () async {
      final database = AppDatabase.memory();
      final tasks = TaskRepository(database);
      await tasks.ensureDefaultCategory();
      expect(
        await tasks.insertCategory(
          const DownloadCategory(id: 'work', name: 'کار', sortOrder: 1),
        ),
        isTrue,
      );
      expect(
        await tasks.insertCategory(
          const DownloadCategory(id: 'dup', name: 'کار', sortOrder: 2),
        ),
        isFalse,
      );
      expect(await tasks.deleteCategory(defaultCategoryId), isFalse);
      final created = DateTime.utc(2026, 11, 29, 8);
      await tasks.upsert(
        DownloadTask(
          id: 'task-1',
          url: 'https://example.com/a.zip',
          fileName: 'a.zip',
          directory: 'path:C:/Downloads',
          status: DownloadStatus.queued,
          bytesReceived: 0,
          totalBytes: null,
          etag: null,
          lastModified: null,
          resumable: false,
          errorMessage: null,
          createdAt: created,
          updatedAt: created,
          categoryId: 'work',
          queueOrder: 4,
        ),
      );
      expect(await tasks.deleteCategory('work'), isTrue);
      final stored = await TaskRepository(database).all();
      expect(stored.single.categoryId, defaultCategoryId);
      expect(stored.single.queueOrder, 4);
      final categories = await TaskRepository(database).categories();
      expect(categories.map((item) => item.id), [defaultCategoryId]);
      expect(await tasks.renameCategory(defaultCategoryId, 'عمومی'), isTrue);
      await database.close();
    },
  );

  test('a version 2 database gains speed, language, categories, and order', () async {
    final file = File(
      '${Directory.systemTemp.path}/dm_v2_${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    final raw = sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 2');
    raw.execute('''
      CREATE TABLE download_tasks (
        id TEXT NOT NULL PRIMARY KEY,
        url TEXT NOT NULL,
        file_name TEXT NOT NULL,
        directory TEXT NOT NULL,
        status TEXT NOT NULL,
        bytes_received INTEGER NOT NULL DEFAULT 0,
        total_bytes INTEGER,
        etag TEXT,
        last_modified TEXT,
        resumable INTEGER NOT NULL DEFAULT 0 CHECK ("resumable" IN (0, 1)),
        error_message TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    raw.execute('''
      CREATE TABLE settings_entries (
        id INTEGER NOT NULL PRIMARY KEY,
        max_concurrent INTEGER NOT NULL DEFAULT 3,
        connections_per_file INTEGER NOT NULL DEFAULT 4,
        save_locator TEXT,
        save_label TEXT
      )
    ''');
    raw.execute('''
      CREATE TABLE download_segments (
        task_id TEXT NOT NULL,
        segment_index INTEGER NOT NULL,
        range_start INTEGER NOT NULL,
        range_end INTEGER NOT NULL,
        bytes_written INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (task_id, segment_index)
      )
    ''');
    final created = DateTime.utc(2026, 1, 2).millisecondsSinceEpoch ~/ 1000;
    raw.execute('''
      INSERT INTO download_tasks (
        id, url, file_name, directory, status, bytes_received, total_bytes,
        etag, last_modified, resumable, error_message, created_at, updated_at
      ) VALUES (
        'old', 'https://example.com/old.bin', 'old.bin', 'path:C:/Downloads',
        'queued', 3, 9, NULL, NULL, 0, NULL, $created, $created
      )
    ''');
    raw.execute('''
      INSERT INTO settings_entries (
        id, max_concurrent, connections_per_file, save_locator, save_label
      ) VALUES (1, 2, 5, 'path:D:/Files', 'D:/Files')
    ''');
    raw.close();

    final database = AppDatabase(NativeDatabase(file));
    final stored = await TaskRepository(database).all();
    final config = await SettingsRepository(database).load();
    final categories = await TaskRepository(database).categories();
    expect(stored.single.categoryId, defaultCategoryId);
    expect(stored.single.queueOrder, 0);
    expect(stored.single.source, DownloadSource.http);
    expect(stored.single.bytesReceived, 3);
    expect(config.maxConcurrent, 2);
    expect(config.connectionsPerFile, 5);
    expect(config.speedLimitKbps, 0);
    expect(config.language, AppLanguage.fa);
    expect(categories.single.name, defaultCategoryName);
    await database.close();
    if (await file.exists()) await file.delete();
  });

  test('torrent source is stored on the task', () async {
    final database = AppDatabase.memory();
    final tasks = TaskRepository(database);
    final created = DateTime.utc(2026, 11, 30);
    await tasks.upsert(
      DownloadTask(
        id: 'torrent-1',
        url: 'magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567',
        fileName: 'نمونه',
        directory: 'path:C:/Downloads',
        status: DownloadStatus.queued,
        bytesReceived: 0,
        totalBytes: 80,
        etag: null,
        lastModified: null,
        resumable: true,
        errorMessage: null,
        createdAt: created,
        updatedAt: created,
        source: DownloadSource.torrent,
      ),
    );
    final stored = await TaskRepository(database).all();
    expect(stored.single.source, DownloadSource.torrent);
    expect(stored.single.fileName, 'نمونه');
    await database.close();
  });

  test('start and completion timestamps round-trip', () async {
    final database = AppDatabase.memory();
    final tasks = TaskRepository(database);
    final started = DateTime.utc(2026, 11, 30, 10);
    final finished = DateTime.utc(2026, 11, 30, 10, 3);
    await tasks.upsert(
      DownloadTask(
        id: 'done',
        url: 'https://example.com/done.zip',
        fileName: 'done.zip',
        directory: 'path:C:/Downloads',
        status: DownloadStatus.completed,
        bytesReceived: 8,
        totalBytes: 8,
        etag: null,
        lastModified: null,
        resumable: false,
        errorMessage: null,
        createdAt: started,
        updatedAt: finished,
        startedAt: started,
        completedAt: finished,
      ),
    );
    final stored = await TaskRepository(database).all();
    expect(stored.single.startedAt!.isAtSameMomentAs(started), isTrue);
    expect(stored.single.completedAt!.isAtSameMomentAs(finished), isTrue);
    await database.close();
  });
}
