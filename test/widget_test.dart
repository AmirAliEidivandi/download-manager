import 'dart:async';

import 'package:download_manager/app.dart';
import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/add_candidates.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/bandwidth_limiter.dart';
import 'package:download_manager/domain/byte_format.dart';
import 'package:download_manager/domain/download_segment.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:download_manager/download_controller.dart';
import 'package:download_manager/engine/download_destination.dart';
import 'package:download_manager/engine/http_download_engine.dart';
import 'package:download_manager/platform/clipboard_history.dart';
import 'package:download_manager/platform/storage_gateway.dart';
import 'package:download_manager/ui/pages/settings_page.dart';
import 'package:download_manager/ui/strings.dart';
import 'package:download_manager/ui/widgets/add_sheet.dart';
import 'package:flutter/services.dart';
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

  testWidgets('running and finished rows show time in both layouts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase.memory();
    final tasks = TaskRepository(database);
    final end = DateTime(2026, 11, 30, 14, 32);
    final start = end.subtract(const Duration(minutes: 3));
    Future<void> store(DownloadTask task) => tasks.upsert(task);
    await store(
      DownloadTask(
        id: 'live',
        url: 'https://example.com/live.mkv',
        fileName: 'زنده.mkv',
        directory: 'path:C:/Downloads',
        status: DownloadStatus.downloading,
        bytesReceived: 10,
        totalBytes: 100,
        etag: null,
        lastModified: null,
        resumable: true,
        errorMessage: null,
        createdAt: start,
        updatedAt: end,
        startedAt: start,
      ),
    );
    await store(
      DownloadTask(
        id: 'done',
        url: 'https://example.com/done.zip',
        fileName: 'پایان.zip',
        directory: 'path:C:/Downloads',
        status: DownloadStatus.completed,
        bytesReceived: 8,
        totalBytes: 8,
        etag: null,
        lastModified: null,
        resumable: false,
        errorMessage: null,
        createdAt: start,
        updatedAt: end,
        startedAt: start,
        completedAt: end,
      ),
    );
    final engine = _IdleEngine();
    final controller = DownloadController(
      tasks: tasks,
      settingsRepository: SettingsRepository(database),
      storage: _FakeStorage(),
      engine: engine,
    );
    await controller.init();
    await tester.pumpWidget(DownloadApp(controller: controller));
    await tester.pump();

    expect(find.text(Fa.estimating), findsOneWidget);
    expect(find.text('تمام‌شده ۱۴:۳۲ · ۳ دقیقه'), findsOneWidget);
    expect(find.textContaining('ثانیه'), findsNothing);

    tester.view.physicalSize = const Size(1100, 900);
    await tester.pumpWidget(DownloadApp(controller: controller));
    await tester.pump();
    expect(find.text(Fa.estimating), findsNWidgets(2));
    expect(find.text('تمام‌شده ۱۴:۳۲ · ۳ دقیقه'), findsOneWidget);
    expect(find.text(Fa.columnTime), findsOneWidget);
    expect(tester.takeException(), isNull);

    await controller.setLanguage(AppLanguage.en);
    await tester.pump();
    expect(find.text(En.estimating), findsNWidgets(2));
    expect(find.text('Completed 14:32 · 3 min'), findsOneWidget);
    expect(
      tester
          .widget<Directionality>(find.byType(Directionality).first)
          .textDirection,
      TextDirection.ltr,
    );

    engine.release();
    await tester.pump();
    await database.close();
  });

  testWidgets('clipboard history action stays off this sheet when hidden', (
    tester,
  ) async {
    final harness = await _harness();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddSheet(
            model: const AddSheetModel(candidates: [], nothingFound: true),
            controller: harness.controller,
            showClipboardHistory: false,
          ),
        ),
      ),
    );
    expect(find.text(Fa.clipboardHistory), findsNothing);
    await harness.close();
  });

  testWidgets('disabled clipboard history explains itself', (tester) async {
    final harness = await _harness();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddSheet(
            model: const AddSheetModel(candidates: [], nothingFound: true),
            controller: harness.controller,
            showClipboardHistory: true,
            readHistory: () async => const ClipboardHistorySnapshot.disabled(),
          ),
        ),
      ),
    );
    await tester.tap(find.text(Fa.clipboardHistory));
    await tester.pumpAndSettle();
    expect(find.text(Fa.clipboardHistoryOff), findsOneWidget);
    expect(find.text(Fa.noLink), findsOneWidget);
    await harness.close();
  });

  testWidgets('clipboard history fills the same checklist', (tester) async {
    final harness = await _harness();
    addTearDown(harness.close);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AddSheet(
            model: const AddSheetModel(candidates: [], nothingFound: true),
            controller: harness.controller,
            showClipboardHistory: true,
            readHistory: () async => const ClipboardHistorySnapshot.ready([
              'see https://example.com/from-history.zip.',
            ]),
          ),
        ),
      ),
    );
    await tester.tap(find.text(Fa.clipboardHistory));
    await tester.pumpAndSettle();
    expect(find.text('https://example.com/from-history.zip'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(find.text(Fa.noLink), findsNothing);
  });

  testWidgets('browser settings stay hidden when the flag is off', (
    tester,
  ) async {
    final harness = await _harness();
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsPage(
          controller: harness.controller,
          showBrowserSettings: false,
        ),
      ),
    );
    expect(find.text(Fa.browserReceive), findsNothing);
    expect(find.text(Fa.browserToken), findsNothing);
    await harness.close();
  });

  testWidgets('browser token can be copied and the switch is saved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final harness = await _harness();
    addTearDown(harness.close);
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsPage(
          controller: harness.controller,
          showBrowserSettings: true,
        ),
      ),
    );
    expect(find.text(Fa.browserReceive), findsOneWidget);
    expect(find.text(Fa.browserAddress), findsOneWidget);
    if (harness.controller.settings.browserToken.isNotEmpty) {
      expect(
        find.text(harness.controller.settings.browserToken),
        findsOneWidget,
      );
    }
    final before = harness.controller.settings.acceptBrowser;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(harness.controller.settings.acceptBrowser, !before);

    String? stored;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments;
          if (args is Map) stored = args['text'] as String?;
          return null;
        }
        if (call.method == 'Clipboard.getData') {
          return <String, dynamic>{'text': stored};
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.tap(find.text(Fa.copyToken));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final copied = await Clipboard.getData(Clipboard.kTextPlain);
    expect(copied?.text, harness.controller.settings.browserToken);
    expect(find.text(Fa.tokenCopied), findsOneWidget);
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
    String? userAgent,
    Map<String, String> extraHeaders = const {},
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

Future<_Harness> _harness() async {
  final database = AppDatabase.memory();
  final controller = DownloadController(
    tasks: TaskRepository(database),
    settingsRepository: SettingsRepository(database),
    storage: _FakeStorage(),
  );
  await controller.init();
  return _Harness(database, controller);
}

class _Harness {
  _Harness(this.database, this.controller);

  final AppDatabase database;
  final DownloadController controller;

  Future<void> close() => database.close();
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
