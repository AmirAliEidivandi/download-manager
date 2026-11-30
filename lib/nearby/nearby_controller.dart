import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../data/nearby_repository.dart';
import '../domain/download_status.dart';
import '../domain/download_task.dart';
import '../domain/url_parser.dart';
import 'lan_address.dart';
import 'nearby_api.dart';
import 'nearby_client.dart';
import 'nearby_models.dart';
import 'nearby_server.dart';
import 'pairing_code.dart';

enum NearbyListenState { off, listening, failed }

enum NearbyPairResult { paired, invalidCode, notFound, rejected, unavailable }

enum NearbySendResult { sent, duplicate, invalid, unreachable }

class NearbyController extends ChangeNotifier {
  NearbyController({
    required this._repository,
    required this._enqueue,
    required this._snapshot,
    NearbyClient? client,
    Uuid? uuid,
    Random? random,
  }) : _client = client ?? NearbyClient(),
       _uuid = uuid ?? const Uuid(),
       _random = random ?? Random.secure();

  final NearbyRepository _repository;
  final Future<int> Function(List<String> urls) _enqueue;
  final List<DownloadTask> Function() _snapshot;
  final NearbyClient _client;
  final Uuid _uuid;
  final Random _random;

  NearbyIdentity? _identity;
  List<PairedDevice> peers = [];
  NearbyListenState listenState = NearbyListenState.off;
  bool hasPrivateLan = false;
  bool busy = false;
  NearbyServer? _server;
  NearbyApi? _api;

  String? get pairingCode => _identity?.pairingCode;
  String? get deviceName => _identity?.deviceName;
  bool get discoverable => _identity?.discoverable ?? false;

  Future<void> init() async {
    final stored = await _repository.loadIdentity();
    if (stored == null) {
      _identity = NearbyIdentity(
        deviceId: _uuid.v4(),
        deviceName: _thisDeviceName(),
        pairingCode: newPairingCode(_random),
        discoverable: false,
      );
      await _repository.saveIdentity(_identity!);
    } else {
      _identity = stored;
    }
    peers = await _repository.peers();
    _api = _buildApi();
    if (_identity!.discoverable) {
      final started = await _listen();
      listenState = started
          ? NearbyListenState.listening
          : NearbyListenState.failed;
    }
    notifyListeners();
  }

  Future<void> setDiscoverable(bool value) async {
    if (busy || _identity == null) return;
    busy = true;
    notifyListeners();
    try {
      if (value) {
        final started = await _listen();
        listenState = started
            ? NearbyListenState.listening
            : NearbyListenState.failed;
        if (!started) await _release();
      } else {
        await _release();
        listenState = NearbyListenState.off;
      }
      _identity = _identity!.copyWith(discoverable: value);
      await _repository.saveIdentity(_identity!);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<NearbyPairResult> pairWithCode(String raw) async {
    final code = normalizePairingCode(raw);
    if (!isPairingCode(code)) return NearbyPairResult.invalidCode;
    if (busy || _identity == null || _api == null) {
      return NearbyPairResult.rejected;
    }
    busy = true;
    notifyListeners();
    final wasOn = _identity!.discoverable;
    try {
      final started = await _listen();
      if (!started) {
        listenState = NearbyListenState.failed;
        return NearbyPairResult.unavailable;
      }
      listenState = NearbyListenState.listening;
      final attempt = await _client.pair(
        code: code,
        self: _identity!,
        listenPort: _server!.httpPort,
      );
      if (attempt.device == null) {
        if (!wasOn) {
          await _release();
          listenState = NearbyListenState.off;
        }
        return attempt.sawHost
            ? NearbyPairResult.rejected
            : NearbyPairResult.notFound;
      }
      await _repository.upsertPeer(attempt.device!);
      peers = await _repository.peers();
      _identity = _identity!.copyWith(discoverable: true);
      await _repository.saveIdentity(_identity!);
      return NearbyPairResult.paired;
    } on Object {
      if (!wasOn) {
        await _release();
        listenState = NearbyListenState.off;
      }
      return NearbyPairResult.rejected;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> removePeer(String id) async {
    await _repository.deletePeer(id);
    peers = await _repository.peers();
    notifyListeners();
  }

  Future<List<RemoteTask>?> fetchQueue(PairedDevice device) {
    return _client.fetchQueue(device);
  }

  Future<NearbySendResult> sendUrl(PairedDevice device, String url) async {
    final trimmed = url.trim();
    if (trimmed.length > 2048 || !isHttpUrl(trimmed)) {
      return NearbySendResult.invalid;
    }
    final accepted = await _client.sendUrl(device, trimmed);
    if (accepted == null) return NearbySendResult.unreachable;
    if (accepted <= 0) return NearbySendResult.duplicate;
    return NearbySendResult.sent;
  }

  NearbyApi _buildApi() {
    return NearbyApi(
      expectedCode: () => _identity?.pairingCode ?? '',
      identity: () => _identity!,
      queue: () {
        final tasks =
            _snapshot()
                .where((task) => task.status != DownloadStatus.canceled)
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return [for (final task in tasks) remoteTaskJson(task)];
      },
      enqueue: (url) => _enqueue([url]),
      rememberPeer: (device) async {
        await _repository.upsertPeer(device);
        peers = await _repository.peers();
        notifyListeners();
      },
    );
  }

  Future<bool> _listen() async {
    final api = _api;
    if (api == null) return false;
    if (_server != null && _server!.isListening) return true;
    try {
      final addresses = await lanBindAddresses();
      hasPrivateLan = includesPrivateLan(addresses);
      await _multicast(true);
      _server = await NearbyServer.start(api: api, addresses: addresses);
      return true;
    } on Object {
      await _release();
      return false;
    }
  }

  Future<void> _release() async {
    final server = _server;
    _server = null;
    if (server != null) await server.close();
    await _multicast(false);
  }

  Future<void> _multicast(bool enabled) async {
    if (!Platform.isAndroid) return;
    try {
      await const MethodChannel('com.downloadmanager.app/platform')
          .invokeMethod<void>('setMulticastLock', enabled);
    } on Object {
      // desktop has no wifi multicast lock
    }
  }

  @override
  void dispose() {
    unawaited(_release());
    super.dispose();
  }
}

String _thisDeviceName() {
  try {
    final cleaned = Platform.localHostname
        .replaceAll(RegExp(r'[\u0000-\u001F]'), '')
        .trim();
    if (cleaned.isEmpty) return 'این دستگاه';
    return cleaned.length <= 64 ? cleaned : cleaned.substring(0, 64);
  } on Object {
    return 'این دستگاه';
  }
}
