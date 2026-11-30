import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/database.dart';
import 'data/nearby_repository.dart';
import 'data/repositories.dart';
import 'download_controller.dart';
import 'nearby/nearby_controller.dart';
import 'platform/storage_gateway.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.openDefault();
  final controller = DownloadController(
    tasks: TaskRepository(database),
    settingsRepository: SettingsRepository(database),
    storage: createStorageGateway(),
    listenForBrowser: true,
  );
  await controller.init();
  final nearby = NearbyController(
    repository: NearbyRepository(database),
    enqueue: controller.addUrls,
    snapshot: () => controller.tasks,
  );
  await nearby.init();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(controller.syncPlatform());
  });
  runApp(DownloadApp(controller: controller, nearby: nearby));
}
