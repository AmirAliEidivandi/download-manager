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
  TextColumn get saveLocator => text().nullable()();
  TextColumn get saveLabel => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [DownloadTasks, SettingsEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  static AppDatabase memory() => AppDatabase(NativeDatabase.memory());

  static Future<AppDatabase> openDefault() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'download_manager.sqlite'));
    return AppDatabase(NativeDatabase(file));
  }
}
