import 'dart:io';

import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('schema 2 settings gain browser columns without a stored choice', () async {
    final file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}dm-schema-${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    final raw = sqlite3.open(file.path);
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
        resumable INTEGER NOT NULL DEFAULT 0,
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
      INSERT INTO settings_entries (
        id, max_concurrent, connections_per_file, save_locator, save_label
      ) VALUES (1, 2, 6, 'path:D:/Files', 'D:/Files')
    ''');
    raw.execute('PRAGMA user_version = 2');
    raw.close();

    final database = AppDatabase(NativeDatabase(file));
    try {
      final settings = await SettingsRepository(database).load();
      expect(settings.maxConcurrent, 2);
      expect(settings.connectionsPerFile, 6);
      expect(settings.saveLocator, 'path:D:/Files');
      expect(settings.acceptBrowser, Platform.isWindows);
      expect(settings.browserToken, isEmpty);
    } finally {
      await database.close();
      if (file.existsSync()) file.deleteSync();
    }
  });

  test('schema 6 tasks gain completion times and finished rows are backfilled', () async {
    final file = File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}dm-schema7-${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    final raw = sqlite3.open(file.path);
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
        resumable INTEGER NOT NULL DEFAULT 0,
        error_message TEXT,
        category_id TEXT NOT NULL DEFAULT 'general',
        queue_order INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        source TEXT NOT NULL DEFAULT 'http'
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
    raw.execute('''
      INSERT INTO download_tasks (
        id, url, file_name, directory, status, bytes_received, total_bytes,
        resumable, created_at, updated_at, source
      ) VALUES (
        'done', 'https://example.com/a.zip', 'a.zip', 'path:C:/Downloads',
        'completed', 10, 10, 0, 1700000000, 1700001800, 'http'
      )
    ''');
    raw.execute('''
      INSERT INTO download_tasks (
        id, url, file_name, directory, status, bytes_received, total_bytes,
        resumable, created_at, updated_at, source
      ) VALUES (
        'wait', 'https://example.com/b.zip', 'b.zip', 'path:C:/Downloads',
        'queued', 0, 10, 0, 1700000001, 1700000001, 'http'
      )
    ''');
    raw.execute('PRAGMA user_version = 6');
    raw.close();

    final database = AppDatabase(NativeDatabase(file));
    try {
      final stored = await TaskRepository(database).all();
      final done = stored.singleWhere((task) => task.id == 'done');
      final waiting = stored.singleWhere((task) => task.id == 'wait');
      expect(done.completedAt, isNotNull);
      expect(done.startedAt, isNotNull);
      expect(done.completedAt!.isAtSameMomentAs(done.updatedAt), isTrue);
      expect(done.startedAt!.isAtSameMomentAs(done.createdAt), isTrue);
      expect(waiting.completedAt, isNull);
      expect(waiting.startedAt, isNull);
    } finally {
      await database.close();
      if (file.existsSync()) file.deleteSync();
    }
  });
}
