import 'dart:convert';
import 'dart:io';

import '../domain/url_parser.dart';
import 'lan_address.dart';
import 'nearby_models.dart';
import 'pairing_code.dart';

class NearbyCall {
  const NearbyCall({
    required this.method,
    required this.path,
    required this.headers,
    required this.body,
    required this.overflow,
    required this.remote,
    required this.localPort,
  });

  final String method;
  final String path;
  final Map<String, String> headers;
  final List<int> body;
  final bool overflow;
  final InternetAddress? remote;
  final int localPort;

  String? header(String name) => headers[name.toLowerCase()];
}

class NearbyResponse {
  const NearbyResponse(this.status, [this.body = '']);

  static const unauthorized = NearbyResponse(401);
  static const badRequest = NearbyResponse(400);
  static const notFound = NearbyResponse(404);

  final int status;
  final String body;

  static NearbyResponse json(int status, Map<String, Object?> payload) {
    return NearbyResponse(status, jsonEncode(payload));
  }
}

class NearbyApi {
  NearbyApi({
    required this.expectedCode,
    required this.identity,
    required this.queue,
    required this.enqueue,
    required this.rememberPeer,
  });

  final String Function() expectedCode;
  final NearbyIdentity Function() identity;
  final List<Map<String, Object?>> Function() queue;
  final Future<int> Function(String url) enqueue;
  final Future<void> Function(PairedDevice device) rememberPeer;

  Future<NearbyResponse> handle(NearbyCall call) async {
    final presented = call.header(nearbyCodeHeader) ?? '';
    if (!pairingCodesMatch(presented, expectedCode())) {
      return NearbyResponse.unauthorized;
    }
    final remote = call.remote;
    if (remote == null || !isLocalOrLan(remote)) {
      return NearbyResponse.unauthorized;
    }
    if (call.overflow) return NearbyResponse.badRequest;

    final path = _normalizePath(call.path);
    if (call.method == 'GET' && path == NearbyPaths.queue) {
      return NearbyResponse.json(200, {'tasks': queue()});
    }
    if (call.method == 'POST' && path == NearbyPaths.queue) {
      return _enqueue(call);
    }
    if (call.method == 'POST' && path == NearbyPaths.pair) {
      return _pair(call, remote);
    }
    return NearbyResponse.notFound;
  }

  Future<NearbyResponse> _enqueue(NearbyCall call) async {
    final payload = _jsonObject(call.body);
    final url = payload?['url'];
    if (url is! String) return NearbyResponse.badRequest;
    final trimmed = url.trim();
    if (trimmed.length > 2048 || !isHttpUrl(trimmed)) {
      return NearbyResponse.badRequest;
    }
    try {
      final accepted = await enqueue(trimmed);
      return NearbyResponse.json(200, {'accepted': accepted});
    } on Object {
      return NearbyResponse.badRequest;
    }
  }

  Future<NearbyResponse> _pair(NearbyCall call, InternetAddress remote) async {
    final payload = _jsonObject(call.body);
    if (payload == null) return NearbyResponse.badRequest;
    final peer = _peerFrom(payload, remote);
    if (peer == null) return NearbyResponse.badRequest;
    try {
      await rememberPeer(peer);
    } on Object {
      return NearbyResponse.badRequest;
    }
    final me = identity();
    return NearbyResponse.json(200, {
      'id': me.deviceId,
      'name': me.deviceName,
      'port': call.localPort,
    });
  }

  PairedDevice? _peerFrom(
    Map<String, dynamic> payload,
    InternetAddress remote,
  ) {
    final id = payload['id'];
    final name = payload['name'];
    final port = payload['port'];
    final code = payload['code'];
    if (id is! String || !isDeviceId(id) || id == identity().deviceId) {
      return null;
    }
    if (name is! String) return null;
    final cleaned = cleanDeviceName(name);
    if (cleaned == null) return null;
    if (port is! int || port < 1 || port > 65535) return null;
    if (code is! String || !isPairingCode(normalizePairingCode(code))) {
      return null;
    }
    return PairedDevice(
      id: id,
      name: cleaned,
      host: remote.address,
      port: port,
      pairingCode: normalizePairingCode(code),
      pairedAt: DateTime.now().toUtc(),
    );
  }
}

String _normalizePath(String path) {
  if (path.length > 1 && path.endsWith('/')) {
    return path.substring(0, path.length - 1);
  }
  return path;
}

Map<String, dynamic>? _jsonObject(List<int> body) {
  if (body.isEmpty) return null;
  try {
    final decoded = jsonDecode(utf8.decode(body));
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry('$key', value));
    }
    return null;
  } on Object {
    return null;
  }
}
