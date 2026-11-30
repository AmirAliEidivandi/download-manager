import 'dart:convert';
import 'dart:io';

import 'package:download_manager/data/database.dart';
import 'package:download_manager/data/nearby_repository.dart';
import 'package:download_manager/data/repositories.dart';
import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/bandwidth_limiter.dart';
import 'package:download_manager/domain/download_segment.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/download_controller.dart';
import 'package:download_manager/engine/download_destination.dart';
import 'package:download_manager/engine/http_download_engine.dart';
import 'package:download_manager/nearby/nearby_api.dart';
import 'package:download_manager/nearby/nearby_models.dart';
import 'package:download_manager/nearby/nearby_server.dart';
import 'package:download_manager/platform/storage_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects malformed and unauthenticated pairing requests', () async {
    final database = AppDatabase.memory();
    final repository = NearbyRepository(database);
    const identity = NearbyIdentity(
      deviceId: 'device-local-1',
      deviceName: 'این دستگاه',
      pairingCode: '123456',
      discoverable: true,
    );
    final api = NearbyApi(
      expectedCode: () => identity.pairingCode,
      identity: () => identity,
      queue: () => const [],
      enqueue: (_) async => fail('unauthenticated request changed the queue'),
      rememberPeer: repository.upsertPeer,
    );
    final server = await NearbyServer.start(
      api: api,
      addresses: [InternetAddress.loopbackIPv4],
      httpPort: 0,
      discovery: false,
    );
    try {
      const peer =
          '{"id":"peer-device-1","name":"لپ‌تاپ","port":47822,"code":"654321"}';

      final missing = await _exchange(port: server.httpPort, body: peer);
      expect(missing.status, 401);
      expect(missing.body, isEmpty);

      final wrong = await _exchange(
        port: server.httpPort,
        code: '000000',
        body: peer,
      );
      expect(wrong.status, 401);
      expect(wrong.body, isEmpty);

      final codeOnlyInBody = await _exchange(
        port: server.httpPort,
        body: '{"id":"peer-device-1","name":"لپ‌تاپ","port":47822,"code":"123456"}',
      );
      expect(codeOnlyInBody.status, 401);

      final malformed = await _exchange(
        port: server.httpPort,
        code: '123456',
        body: '{',
      );
      expect(malformed.status, 400);
      expect(malformed.body, isEmpty);

      final incomplete = await _exchange(
        port: server.httpPort,
        code: '123456',
        body: '{"id":"peer-device-1"}',
      );
      expect(incomplete.status, 400);
      expect(await repository.peers(), isEmpty);

      final accepted = await _exchange(
        port: server.httpPort,
        code: '123456',
        body: peer,
      );
      expect(accepted.status, 200);
      final stored = await repository.peers();
      expect(stored, hasLength(1));
      expect(stored.single.id, 'peer-device-1');
      expect(stored.single.host, '127.0.0.1');
      expect(stored.single.pairingCode, '654321');
      expect(stored.single.name, 'لپ‌تاپ');

      final rejectedAfter = await _exchange(
        port: server.httpPort,
        code: '999999',
        body:
            '{"id":"peer-device-2","name":"دیگر","port":47822,"code":"111111"}',
      );
      expect(rejectedAfter.status, 401);
      expect(await repository.peers(), hasLength(1));
    } finally {
      await server.close();
      await database.close();
    }
  });

  test('accepts a url into the local queue through the api', () async {
    final database = AppDatabase.memory();
    final tasks = TaskRepository(database);
    final controller = DownloadController(
      tasks: tasks,
      settingsRepository: SettingsRepository(database),
      storage: _MemoryStorage(),
      engine: _IdleEngine(),
    );
    await controller.init();
    const identity = NearbyIdentity(
      deviceId: 'device-local-1',
      deviceName: 'این دستگاه',
      pairingCode: '123456',
      discoverable: true,
    );
    final api = NearbyApi(
      expectedCode: () => identity.pairingCode,
      identity: () => identity,
      queue: () => [for (final task in controller.tasks) remoteTaskJson(task)],
      enqueue: (url) => controller.addUrls([url]),
      rememberPeer: (_) async {},
    );
    final server = await NearbyServer.start(
      api: api,
      addresses: [InternetAddress.loopbackIPv4],
      httpPort: 0,
      discovery: false,
    );
    const url = 'https://example.com/nearby.zip';
    try {
      final missing = await _exchange(
        port: server.httpPort,
        path: '/v1/queue',
        body: '{"url":"$url"}',
      );
      expect(missing.status, 401);
      expect(controller.tasks, isEmpty);

      final malformed = await _exchange(
        port: server.httpPort,
        path: '/v1/queue',
        code: '123456',
        body: '{"url":',
      );
      expect(malformed.status, 400);
      expect(controller.tasks, isEmpty);

      final rejectedUrl = await _exchange(
        port: server.httpPort,
        path: '/v1/queue',
        code: '123456',
        body: '{"url":"ftp://example.com/a.bin"}',
      );
      expect(rejectedUrl.status, 400);
      expect(controller.tasks, isEmpty);

      final accepted = await _exchange(
        port: server.httpPort,
        path: '/v1/queue',
        code: '123456',
        body: '{"url":"$url"}',
      );
      expect(accepted.status, 200);
      expect(jsonDecode(accepted.body), {'accepted': 1});
      expect(controller.tasks.map((task) => task.url), contains(url));

      final again = await _exchange(
        port: server.httpPort,
        path: '/v1/queue',
        code: '000000',
        body: '{"url":"https://example.com/other.zip"}',
      );
      expect(again.status, 401);
      expect(controller.tasks, hasLength(1));
      expect(controller.tasks.single.url, url);

      final queued = await _exchange(
        port: server.httpPort,
        method: 'GET',
        path: '/v1/queue',
        code: '123456',
      );
      expect(queued.status, 200);
      final payload = jsonDecode(queued.body) as Map<String, dynamic>;
      final listed = payload['tasks'] as List<dynamic>;
      expect(listed, hasLength(1));
      expect(listed.single['url'], url);

      await _until(
        () => controller.tasks.single.status == DownloadStatus.failed,
      );
    } finally {
      await server.close();
      await database.close();
    }
  });
}

Future<({int status, String body})> _exchange({
  required int port,
  String method = 'POST',
  String path = '/v1/pair',
  String? code,
  String? body,
}) async {
  final client = HttpClient();
  client.findProxy = (_) => 'DIRECT';
  client.connectionTimeout = const Duration(seconds: 3);
  try {
    final request = await client.openUrl(
      method,
      Uri.parse('http://127.0.0.1:$port$path'),
    );
    request.followRedirects = false;
    if (code != null) request.headers.set('X-Pairing-Code', code);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(body);
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    return (status: response.statusCode, body: text);
  } finally {
    client.close(force: true);
  }
}

Future<void> _until(bool Function() done) async {
  for (var attempt = 0; attempt < 50; attempt++) {
    if (done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('timed out waiting for the queued download to settle');
}

class _IdleEngine extends HttpDownloadEngine {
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
    return const EngineResult(
      completed: false,
      stopped: false,
      errorMessage: 'idle',
      bytesReceived: 0,
      totalBytes: null,
      etag: null,
      lastModified: null,
      resumable: false,
    );
  }
}

class _MemoryStorage extends StorageGateway {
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
