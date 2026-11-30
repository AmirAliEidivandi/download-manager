import 'http_download_engine.dart';

class TorrentFileSummary {
  const TorrentFileSummary({
    required this.infohashHex,
    required this.name,
    required this.totalBytes,
  });

  final String infohashHex;
  final String name;
  final int totalBytes;
}

class TorrentSnapshot {
  const TorrentSnapshot({
    required this.bytesReceived,
    required this.totalBytes,
    this.contentName,
  });

  final int bytesReceived;
  final int? totalBytes;
  final String? contentName;
}

abstract class TorrentDownloader {
  Future<TorrentFileSummary> readTorrentFile(String path);

  Future<void> keepTorrentFile({
    required String taskId,
    required String sourcePath,
  });

  Future<EngineResult> download({
    required String taskId,
    required String magnetUri,
    required String savePath,
    required bool Function() shouldStop,
    void Function(TorrentSnapshot snapshot)? onSnapshot,
  });

  Future<void> discard({
    required String taskId,
    required String savePath,
    required String contentName,
    required bool deleteFiles,
  });

  Future<void> close();
}
