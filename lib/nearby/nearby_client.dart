import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'lan_address.dart';
import 'nearby_models.dart';
import 'pairing_code.dart';

class DiscoveredHost {
  const DiscoveredHost({
    required this.id,
    required this.name,
    required this.address,
    required this.port,
  });

  final String id;
  final String name;
  final InternetAddress address;
  final int port;
}

class PairHandshake {
  const PairHandshake({required this.device, required this.sawHost});

  final PairedDevice? device;
  final bool sawHost;
}

class _HttpResult {
  const _HttpResult(this.status, this.body);

  final int status;
  final String body;
}

class NearbyClient {
  Future<PairHandshake> pair({
    required String code,
    required NearbyIdentity self,
    required int listenPort,
  }) async {
    final hosts = await discover(code);
    for (final host in hosts) {
      final device = await _handshake(
        host: host,
        self: self,
        code: code,
        listenPort: listenPort,
      );
      if (device != null) {
        return PairHandshake(device: device, sawHost: true);
      }
    }
    return PairHandshake(device: null, sawHost: hosts.isNotEmpty);
  }

  Future<List<DiscoveredHost>> discover(String code) async {
    final addresses = await lanBindAddresses();
    final sockets = <RawDatagramSocket>[];
    final hosts = <DiscoveredHost>[];
    final seen = <String>{};
    try {
      for (final address in addresses) {
        try {
          final socket = await RawDatagramSocket.bind(address, 0);
          socket.broadcastEnabled = true;
          sockets.add(socket);
          socket.listen((event) {
            if (event != RawSocketEvent.read) return;
            Datagram? datagram = socket.receive();
            while (datagram != null) {
              final host = _parseHere(datagram);
              if (host != null) {
                final key = '${host.id}@${host.address.address}:${host.port}';
                if (seen.add(key)) hosts.add(host);
              }
              datagram = socket.receive();
            }
          }, onError: (_, _) {});
        } on Object {
          // this interface cannot send a probe
        }
      }
      if (sockets.isEmpty) return const [];
      final payload = utf8.encode(
        jsonEncode({'v': 1, 'op': 'find', 'code': code}),
      );
      for (final socket in sockets) {
        _sendProbes(socket, payload);
      }
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      return hosts;
    } finally {
      for (final socket in sockets) {
        socket.close();
      }
    }
  }

  Future<List<RemoteTask>?> fetchQueue(PairedDevice device) async {
    final response = await _request(
      device: device,
      method: 'GET',
      path: NearbyPaths.queue,
    );
    if (response == null || response.status != 200) return null;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['tasks'] is! List) return null;
      final tasks = <RemoteTask>[];
      for (final item in decoded['tasks'] as List) {
        final task = RemoteTask.parse(item);
        if (task != null) tasks.add(task);
      }
      return tasks;
    } on Object {
      return null;
    }
  }

  Future<int?> sendUrl(PairedDevice device, String url) async {
    final response = await _request(
      device: device,
      method: 'POST',
      path: NearbyPaths.queue,
      jsonBody: {'url': url},
    );
    if (response == null || response.status != 200) return null;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['accepted'] is! int) return null;
      return decoded['accepted'] as int;
    } on Object {
      return null;
    }
  }

  Future<PairedDevice?> _handshake({
    required DiscoveredHost host,
    required NearbyIdentity self,
    required String code,
    required int listenPort,
  }) async {
    final response = await _request(
      host: host.address,
      port: host.port,
      code: code,
      method: 'POST',
      path: NearbyPaths.pair,
      jsonBody: {
        'id': self.deviceId,
        'name': self.deviceName,
        'port': listenPort,
        'code': self.pairingCode,
      },
    );
    if (response == null || response.status != 200) return null;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return null;
      final id = decoded['id'];
      final name = decoded['name'];
      if (id is! String || id != host.id || !isDeviceId(id)) return null;
      final cleaned = name is String ? cleanDeviceName(name) : null;
      return PairedDevice(
        id: id,
        name: cleaned ?? host.name,
        host: host.address.address,
        port: host.port,
        pairingCode: code,
        pairedAt: DateTime.now().toUtc(),
      );
    } on Object {
      return null;
    }
  }

  void _sendProbes(RawDatagramSocket socket, List<int> payload) {
    socket.send(payload, InternetAddress('255.255.255.255'), NearbyPorts.udp);
    socket.send(payload, InternetAddress.loopbackIPv4, NearbyPorts.udp);
    final bound = socket.address;
    if (!isPrivateLan(bound)) return;
    final bytes = bound.rawAddress;
    final broadcast = InternetAddress(
      '${bytes[0]}.${bytes[1]}.${bytes[2]}.255',
    );
    socket.send(payload, broadcast, NearbyPorts.udp);
  }

  Future<_HttpResult?> _request({
    PairedDevice? device,
    InternetAddress? host,
    int? port,
    String? code,
    required String method,
    required String path,
    Map<String, Object?>? jsonBody,
  }) async {
    final address =
        host ?? (device == null ? null : InternetAddress.tryParse(device.host));
    final targetPort = port ?? device?.port;
    final pairingCode = code ?? device?.pairingCode;
    if (address == null || targetPort == null || pairingCode == null) {
      return null;
    }
    if (!isLocalOrLan(address)) return null;
    final client = HttpClient();
    client.findProxy = (_) => 'DIRECT';
    client.connectionTimeout = const Duration(seconds: 3);
    try {
      final request = await client
          .openUrl(
            method,
            Uri.parse('http://${address.address}:$targetPort$path'),
          )
          .timeout(const Duration(seconds: 4));
      request.followRedirects = false;
      request.persistentConnection = false;
      request.headers.set('X-Pairing-Code', pairingCode);
      if (jsonBody != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(jsonBody));
      }
      final response = await request.close().timeout(
        const Duration(seconds: 4),
      );
      if (response.isRedirect) return null;
      final builder = BytesBuilder(copy: false);
      var overflow = false;
      await for (final chunk in response.timeout(const Duration(seconds: 4))) {
        if (builder.length + chunk.length > 65536) {
          overflow = true;
          break;
        }
        builder.add(chunk);
      }
      if (overflow) return null;
      return _HttpResult(response.statusCode, utf8.decode(builder.takeBytes()));
    } on Object {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

DiscoveredHost? _parseHere(Datagram datagram) {
  if (datagram.data.length > 1024) return null;
  if (!isLocalOrLan(datagram.address)) return null;
  try {
    final decoded = jsonDecode(utf8.decode(datagram.data));
    if (decoded is! Map) return null;
    if (decoded['v'] != 1 || decoded['op'] != 'here') return null;
    final id = decoded['id'];
    final name = decoded['name'];
    final port = decoded['port'];
    if (id is! String || !isDeviceId(id)) return null;
    if (name is! String || cleanDeviceName(name) == null) return null;
    if (port is! int || port < 1 || port > 65535) return null;
    return DiscoveredHost(
      id: id,
      name: cleanDeviceName(name)!,
      address: datagram.address,
      port: port,
    );
  } on Object {
    return null;
  }
}
