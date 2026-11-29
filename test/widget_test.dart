import 'package:download_manager/app.dart';
import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/download_controller.dart';
import 'package:download_manager/engine/download_destination.dart';
import 'package:download_manager/platform/storage_gateway.dart';
import 'package:download_manager/ui/strings.dart';
import 'package:flutter_test/flutter_test.dart';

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
    await database.close();
  });
}

class _FakeStorage implements StorageGateway {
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
