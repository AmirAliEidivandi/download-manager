import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'lan_address.dart';
import 'nearby_api.dart';
import 'nearby_models.dart';
import 'pairing_code.dart';

class NearbyServer {
  NearbyServer._(this._http, this._udp);

  final List<HttpServer> _http;
  final List<RawDatagramSocket> _udp;

  int get httpPort => _http.first.port;

  bool get isListening => _http.isNotEmpty;

  static Future<NearbyServer> start({
    required NearbyApi api,
    required List<InternetAddress> addresses,
    int httpPort = NearbyPorts.http,
    bool discovery = true,
  }) async {
    final wanted = [
      for (final address in addresses)
        if (isLocalOrLan(address)) address,
    ];
    final needsLan = wanted.any(isPrivateLan);
    final http = <HttpServer>[];
    var port = httpPort;
    var boundPrivateHttp = false;
    for (final address in wanted) {
      final server = await _bindHttp(address, port, api);
      if (server == null) continue;
      http.add(server);
      if (isPrivateLan(address)) boundPrivateHttp = true;
      if (port == 0) port = server.port;
    }
    if (http.isEmpty || (needsLan && !boundPrivateHttp)) {
      for (final server in http) {
        await server.close(force: true);
      }
      throw StateError('nearby http bind failed');
    }

    final udp = <RawDatagramSocket>[];
    if (discovery) {
      var boundPrivateUdp = false;
      for (final address in wanted) {
        final socket = await _bindUdp(address, api, http.first.port);
        if (socket == null) continue;
        udp.add(socket);
        if (isPrivateLan(address)) boundPrivateUdp = true;
      }
      if (udp.isEmpty || (needsLan && !boundPrivateUdp)) {
        for (final server in http) {
          await server.close(force: true);
        }
        for (final socket in udp) {
          socket.close();
        }
        throw StateError('nearby discovery bind failed');
      }
    }
    return NearbyServer._(http, udp);
  }

  Future<void> close() async {
    for (final server in _http) {
      await server.close(force: true);
    }
    for (final socket in _udp) {
      socket.close();
    }
    _http.clear();
    _udp.clear();
  }
}

Future<HttpServer?> _bindHttp(
  InternetAddress address,
  int port,
  NearbyApi api,
) async {
  try {
    final server = await HttpServer.bind(address, port);
    server.listen((request) {
      unawaited(_serve(request, api));
    }, onError: (_, _) {});
    return server;
  } on Object {
    return null;
  }
}

Future<void> _serve(HttpRequest request, NearbyApi api) async {
  try {
    final body = await _readBody(request);
    final headers = <String, String>{};
    request.headers.forEach((name, values) {
      if (values.isEmpty) return;
      headers[name.toLowerCase()] = values.first;
    });
    final result = await api.handle(
      NearbyCall(
        method: request.method.toUpperCase(),
        path: request.uri.path,
        headers: headers,
        body: body.bytes,
        overflow: body.overflow,
        remote: request.connectionInfo?.remoteAddress,
        localPort: request.connectionInfo?.localPort ?? 0,
      ),
    );
    request.response.statusCode = result.status;
    request.response.persistentConnection = false;
    if (result.body.isNotEmpty) {
      request.response.headers.contentType = ContentType.json;
      request.response.write(result.body);
    }
    await request.response.close();
  } on Object {
    try {
      await request.response.close();
    } on Object {
      // the client already went away
    }
  }
}

Future<({List<int> bytes, bool overflow})> _readBody(
  HttpRequest request,
) async {
  final builder = BytesBuilder(copy: false);
  var overflow = false;
  await for (final chunk in request) {
    if (!overflow && builder.length + chunk.length > nearbyMaxBodyBytes) {
      overflow = true;
    }
    if (!overflow) builder.add(chunk);
  }
  return (
    bytes: overflow ? const <int>[] : builder.takeBytes(),
    overflow: overflow,
  );
}

Future<RawDatagramSocket?> _bindUdp(
  InternetAddress address,
  NearbyApi api,
  int httpPort,
) async {
  try {
    final socket = await RawDatagramSocket.bind(address, NearbyPorts.udp);
    socket.listen((event) {
      if (event != RawSocketEvent.read) return;
      Datagram? datagram = socket.receive();
      while (datagram != null) {
        _reply(socket, datagram, api, httpPort);
        datagram = socket.receive();
      }
    }, onError: (_, _) {});
    return socket;
  } on Object {
    return null;
  }
}

void _reply(
  RawDatagramSocket socket,
  Datagram datagram,
  NearbyApi api,
  int httpPort,
) {
  if (datagram.data.length > 1024) return;
  if (!isLocalOrLan(datagram.address)) return;
  final probe = _parseFind(datagram.data);
  if (probe == null || !pairingCodesMatch(probe, api.expectedCode())) return;
  final me = api.identity();
  final payload = utf8.encode(
    jsonEncode({
      'v': 1,
      'op': 'here',
      'id': me.deviceId,
      'name': me.deviceName,
      'port': httpPort,
    }),
  );
  socket.send(payload, datagram.address, datagram.port);
}

String? _parseFind(List<int> bytes) {
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is! Map) return null;
    if (decoded['v'] != 1 || decoded['op'] != 'find') return null;
    final code = decoded['code'];
    if (code is! String) return null;
    return code;
  } on Object {
    return null;
  }
}
