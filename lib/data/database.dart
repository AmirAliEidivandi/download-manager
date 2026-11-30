import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

@DataClassName('TaskRow')
class DownloadTasks extends Table {
  TextColumn get id => text()();
  TextColumn get url => text()();
  TextColumn get fileName => text()();
  TextColumn get directory => text()();
  TextColumn get status => text()();
  IntColumn get bytesReceived => integer().withDefault(const Constant(0))();
  IntColumn get totalBytes => integer().nullable()();
  TextColumn get etag => text().nullable()();
  TextColumn get lastModified => text().nullable()();
  BoolColumn get resumable => boolean().withDefault(const Constant(false))();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SettingsRow')
class SettingsEntries extends Table {
  IntColumn get id => integer()();
  IntColumn get maxConcurrent => integer().withDefault(const Constant(3))();
  IntColumn get connectionsPerFile =>
      integer().withDefault(const Constant(4))();
  TextColumn get saveLocator => text().nullable()();
  TextColumn get saveLabel => text().nullable()();
  BoolColumn get acceptBrowser => boolean().nullable()();
  TextColumn get browserToken => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SegmentRow')
class DownloadSegments extends Table {
  TextColumn get taskId => text()();
  IntColumn get segmentIndex => integer()();
  IntColumn get rangeStart => integer()();
  IntColumn get rangeEnd => integer()();
  IntColumn get bytesWritten => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {taskId, segmentIndex};
}

@DriftDatabase(tables: [DownloadTasks, SettingsEntries, DownloadSegments])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(
          settingsEntries,
          settingsEntries.connectionsPerFile,
        );
        await migrator.createTable(downloadSegments);
      }
      if (from < 3) {
        await migrator.addColumn(
          settingsEntries,
          settingsEntries.acceptBrowser,
        );
        await migrator.addColumn(settingsEntries, settingsEntries.browserToken);
      }
    },
  );

  static AppDatabase memory() => AppDatabase(NativeDatabase.memory());

  static Future<AppDatabase> openDefault() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'download_manager.sqlite'));
    return AppDatabase(NativeDatabase(file));
  }
}
