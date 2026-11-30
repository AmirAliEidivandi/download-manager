import 'dart:io';

import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/browser_token.dart';
import 'package:download_manager/domain/download_segment.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:flutter_test/flutter_test.dart';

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
        ),
      );

      final reloadedTasks = TaskRepository(database);
      final reloadedSettings = SettingsRepository(database);
      final stored = await reloadedTasks.all();
      final config = await reloadedSettings.load();
      expect(stored, hasLength(1));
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
}
