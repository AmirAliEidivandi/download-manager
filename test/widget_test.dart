import 'dart:async';

import 'package:download_manager/app.dart';
import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/bandwidth_limiter.dart';
import 'package:download_manager/domain/byte_format.dart';
import 'package:download_manager/domain/download_segment.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:download_manager/download_controller.dart';
import 'package:download_manager/engine/download_destination.dart';
import 'package:download_manager/engine/http_download_engine.dart';
import 'package:download_manager/platform/storage_gateway.dart';
import 'package:download_manager/ui/strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('empty home offers clipboard add', (tester) async {
    final database = AppDatabase.memory();
    final controller = DownloadController(
      tasks: TaskRepository(database),
      settingsRepository: SettingsRepository(database),
      storage: _FakeStorage(),
    );
    await controller.init();
    await tester.pumpWidget(DownloadApp(controller: controller));
    expect(find.text(Fa.appName), findsOneWidget);
    expect(find.text(Fa.empty), findsOneWidget);
    expect(find.text(Fa.addFromClipboard), findsOneWidget);
    expect(find.text(Fa.emptyHint), findsOneWidget);
    await database.close();
  });

  testWidgets('phone layout shows a finished row and filters', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    final tasks = TaskRepository(database);
    final now = DateTime.utc(2026, 11, 29);
    await tasks.upsert(
      DownloadTask(
        id: 'task-1',
        url: 'https://example.com/notes.pdf',
        fileName: 'یادداشت.pdf',
        directory: 'path:C:/Downloads',
        status: DownloadStatus.completed,
        bytesReceived: 120,
        totalBytes: 120,
        etag: null,
        lastModified: null,
        resumable: false,
        errorMessage: null,
        createdAt: now,
        updatedAt: now,
      ),
    );
    final controller = DownloadController(
      tasks: tasks,
      settingsRepository: SettingsRepository(database),
      storage: _FakeStorage(),
    );
    await controller.init();
    await tester.pumpWidget(DownloadApp(controller: controller));
    await tester.pump();

    expect(find.text('یادداشت.pdf'), findsOneWidget);
    expect(find.text('${toPersianDigits('100')}٪'), findsOneWidget);
    expect(find.text(Fa.openFile), findsOneWidget);
    expect(find.text(Fa.showInFolder), findsOneWidget);
    expect(find.text(Fa.delete), findsOneWidget);
    expect(
      tester.getCenter(find.widgetWithText(TextButton, Fa.all)).dx,
      greaterThan(
        tester.getCenter(find.widgetWithText(TextButton, Fa.failed)).dx,
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(TextButton, Fa.failed));
    await tester.pump();
    expect(find.text('یادداشت.pdf'), findsNothing);
    expect(find.text(Fa.filterEmpty), findsOneWidget);

    tester.view.physicalSize = const Size(780, 360);
    await tester.pumpWidget(DownloadApp(controller: controller));
    await tester.pump();
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(780, 900);
    await tester.pumpWidget(DownloadApp(controller: controller));
    await tester.pump();
    await tester.tap(find.byTooltip(Fa.settings));
    await tester.pumpAndSettle();
    expect(find.text(Fa.saveFolder), findsOneWidget);
    expect(find.text(Fa.concurrency), findsOneWidget);
    expect(find.text(Fa.connectionsPerFile), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(const ValueKey('concurrent-1'))).dx,
      greaterThan(
        tester.getCenter(find.byKey(const ValueKey('concurrent-5'))).dx,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('concurrent-4')));
    await tester.pumpAndSettle();
    expect(controller.settings.maxConcurrent, 4);
    await tester.tap(find.byKey(const ValueKey('connections-6')));
    await tester.pumpAndSettle();
    expect(controller.settings.connectionsPerFile, 6);
    expect(tester.takeException(), isNull);

    await database.close();
  });

  testWidgets('language, speed limit, category filter, and queue order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    final tasks = TaskRepository(database);
    final settings = SettingsRepository(database);
    await settings.save(
      const AppSettings(maxConcurrent: 1, saveLocator: null, saveLabel: null),
    );
    Future<void> queued(String id, String name, DateTime created, int order) {
      return tasks.upsert(
        DownloadTask(
          id: id,
          url: 'https://example.com/$name',
          fileName: name,
          directory: 'path:C:/Downloads',
          status: DownloadStatus.queued,
          bytesReceived: 0,
          totalBytes: 10,
          etag: null,
          lastModified: null,
          resumable: false,
          errorMessage: null,
          createdAt: created,
          updatedAt: created,
          queueOrder: order,
        ),
      );
    }

    await queued('active', 'a.bin', DateTime.utc(2026, 11, 27), 0);
    await queued('queued-a', 'b.bin', DateTime.utc(2026, 11, 28), 1);
    await queued('queued-b', 'c.bin', DateTime.utc(2026, 11, 29), 2);
    final engine = _IdleEngine();
    final controller = DownloadController(
      tasks: tasks,
      settingsRepository: settings,
      storage: _FakeStorage(),
      engine: engine,
    );
    await controller.init();
    await tester.pumpWidget(DownloadApp(controller: controller));
    await tester.pump();

    expect(
      tester.getTopLeft(find.text('b.bin')).dy,
      lessThan(tester.getTopLeft(find.text('c.bin')).dy),
    );
    await controller.reorderQueued(['queued-b', 'queued-a']);
    await tester.pump();
    expect(
      tester.getTopLeft(find.text('c.bin')).dy,
      lessThan(tester.getTopLeft(find.text('b.bin')).dy),
    );

    await controller.addCategory('ویدیو');
    await tester.pump();
    expect(find.text('ویدیو'), findsWidgets);
    await tester.tap(find.text('ویدیو').first);
    await tester.pump();
    expect(find.text('a.bin'), findsNothing);
    expect(find.text(Fa.filterEmpty), findsOneWidget);

    await tester.tap(find.byTooltip(Fa.settings));
    await tester.pumpAndSettle();
    expect(find.text(Fa.speedLimit), findsOneWidget);
    expect(find.text(Fa.language), findsOneWidget);
    expect(find.text(Fa.categories), findsOneWidget);
    await tester.enterText(find.byType(TextField), '128');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(controller.settings.speedLimitKbps, 128);

    await tester.tap(find.byKey(const ValueKey('language-en')));
    await tester.pumpAndSettle();
    expect(controller.settings.language, AppLanguage.en);
    expect(find.text('Speed limit'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(
      tester
          .widget<Directionality>(find.byType(Directionality).first)
          .textDirection,
      TextDirection.ltr,
    );
    expect(find.text('4'), findsWidgets);
    expect(tester.takeException(), isNull);
    engine.release();
    await tester.pump();
    await database.close();
  });
}

class _IdleEngine extends HttpDownloadEngine {
  final List<Completer<void>> _gates = [];

  void release() {
    for (final gate in _gates) {
      if (!gate.isCompleted) gate.complete();
    }
  }

  @override
  Future<EngineResult> download({
    required Uri url,
    required Future<int> Function() partialLength,
    required Future<DownloadDestination> Function(
      DownloadHeaders headers, {
      required bool append,
    })
    openDestination,
    String? etag,
    String? lastModified,
    bool Function()? shouldStop,
    void Function(TransferProgress progress)? onProgress,
    int connections = 1,
    List<DownloadSegment> savedSegments = const [],
    Future<void> Function(List<DownloadSegment> segments)? onSegments,
    BandwidthLimiter? limiter,
  }) async {
    final gate = Completer<void>();
    _gates.add(gate);
    await gate.future;
    return const EngineResult(
      completed: false,
      stopped: true,
      errorMessage: null,
      bytesReceived: 0,
      totalBytes: null,
      etag: null,
      lastModified: null,
      resumable: false,
    );
  }
}

class _FakeStorage extends StorageGateway {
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
