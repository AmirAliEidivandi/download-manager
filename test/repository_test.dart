import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/download_segment.dart';
import 'package:download_manager/domain/download_source.dart';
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
      await database.close();
    },
  );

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
}
