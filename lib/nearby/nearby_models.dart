import '../domain/download_task.dart';

abstract final class NearbyPorts {
  static const udp = 47821;
  static const http = 47822;
}

abstract final class NearbyPaths {
  static const queue = '/v1/queue';
  static const pair = '/v1/pair';
}

const nearbyCodeHeader = 'x-pairing-code';
const nearbyMaxBodyBytes = 4096;

class NearbyIdentity {
  const NearbyIdentity({
    required this.deviceId,
    required this.deviceName,
    required this.pairingCode,
    required this.discoverable,
  });

  final String deviceId;
  final String deviceName;
  final String pairingCode;
  final bool discoverable;

  NearbyIdentity copyWith({
    String? deviceName,
    String? pairingCode,
    bool? discoverable,
  }) {
    return NearbyIdentity(
      deviceId: deviceId,
      deviceName: deviceName ?? this.deviceName,
      pairingCode: pairingCode ?? this.pairingCode,
      discoverable: discoverable ?? this.discoverable,
    );
  }
}

class PairedDevice {
  const PairedDevice({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.pairingCode,
    required this.pairedAt,
  });

  final String id;
  final String name;
  final String host;
  final int port;
  final String pairingCode;
  final DateTime pairedAt;
}

class RemoteTask {
  const RemoteTask({
    required this.id,
    required this.url,
    required this.fileName,
    required this.status,
    required this.bytesReceived,
    required this.totalBytes,
  });

  final String id;
  final String url;
  final String fileName;
  final String status;
  final int bytesReceived;
  final int? totalBytes;

  static RemoteTask? parse(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final url = value['url'];
    final fileName = value['fileName'];
    final status = value['status'];
    final received = value['bytesReceived'];
    final total = value['totalBytes'];
    if (id is! String || url is! String || fileName is! String) return null;
    if (status is! String || received is! int) return null;
    if (total != null && total is! int) return null;
    return RemoteTask(
      id: id,
      url: url,
      fileName: fileName,
      status: status,
      bytesReceived: received,
      totalBytes: total,
    );
  }
}

Map<String, Object?> remoteTaskJson(DownloadTask task) {
  return {
    'id': task.id,
    'url': task.url,
    'fileName': task.fileName,
    'status': task.status.name,
    'bytesReceived': task.bytesReceived,
    'totalBytes': task.totalBytes,
  };
}
