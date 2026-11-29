import 'dart:io';

import '../domain/download_errors.dart';
import 'download_destination.dart';

class DownloadHeaders {
  const DownloadHeaders({
    required this.statusCode,
    required this.etag,
    required this.lastModified,
    required this.contentDisposition,
    required this.totalBytes,
    required this.resumable,
  });

  final int statusCode;
  final String? etag;
  final String? lastModified;
  final String? contentDisposition;
  final int? totalBytes;
  final bool resumable;
}

class TransferProgress {
  const TransferProgress({
    required this.bytesReceived,
    required this.totalBytes,
    required this.etag,
    required this.lastModified,
    required this.resumable,
  });

  final int bytesReceived;
  final int? totalBytes;
  final String? etag;
  final String? lastModified;
  final bool resumable;
}

class EngineResult {
  const EngineResult({
    required this.completed,
    required this.stopped,
    required this.errorMessage,
    required this.bytesReceived,
    required this.totalBytes,
    required this.etag,
    required this.lastModified,
    required this.resumable,
  });

  final bool completed;
  final bool stopped;
  final String? errorMessage;
  final int bytesReceived;
  final int? totalBytes;
  final String? etag;
  final String? lastModified;
  final bool resumable;

  bool get failed => errorMessage != null;
}

class HttpDownloadEngine {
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
  }) async {
    if (url.scheme != 'http' && url.scheme != 'https') {
      return _failed(DownloadErrors.failed, bytes: 0);
    }
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 30);
    client.userAgent = 'DownloadManager/0.1.0';
    var received = 0;
    int? total;
    String? responseEtag = etag;
    String? responseModified = lastModified;
    var resumable = false;
    try {
      var start = await partialLength();
      if (start < 0) start = 0;
      var attempt = 0;
      while (attempt < 2) {
        attempt++;
        if (shouldStop?.call() ?? false) {
          return _stopped(
            bytes: start,
            total: total,
            etag: responseEtag,
            lastModified: responseModified,
            resumable: resumable,
          );
        }
        final response = await _send(
          client,
          url,
          start: start,
          etag: etag,
          lastModified: lastModified,
        );
        final code = response.statusCode;
        if (code == HttpStatus.notFound) {
          await _drain(response);
          return _failed(DownloadErrors.notFound, bytes: start);
        }
        if (code == HttpStatus.forbidden) {
          await _drain(response);
          return _failed(DownloadErrors.forbidden, bytes: start);
        }
        if (code == HttpStatus.requestedRangeNotSatisfiable) {
          await _drain(response);
          if (start == 0) return _failed(DownloadErrors.failed, bytes: 0);
          start = 0;
          continue;
        }
        final headers = _headers(response, fallbackStart: start);
        final validatorsOk = _validatorsMatch(
          storedEtag: etag,
          storedModified: lastModified,
          responseEtag: headers.etag,
          responseModified: headers.lastModified,
        );
        if (start > 0 && code == HttpStatus.partialContent && !validatorsOk) {
          await _drain(response);
          start = 0;
          etag = null;
          lastModified = null;
          continue;
        }
        if (code != HttpStatus.ok && code != HttpStatus.partialContent) {
          await _drain(response);
          return _failed(DownloadErrors.failed, bytes: start);
        }
        final append = code == HttpStatus.partialContent && start > 0;
        final writeStart = append ? start : 0;
        responseEtag = headers.etag ?? responseEtag;
        responseModified = headers.lastModified ?? responseModified;
        resumable = headers.resumable;
        total = headers.totalBytes;
        final destination = await openDestination(headers, append: append);
        final writer = await destination.openWriter(truncate: !append);
        received = writeStart;
        String? failedMessage;
        var stopped = false;
        try {
          await for (final chunk in response) {
            if (shouldStop?.call() ?? false) {
              stopped = true;
              break;
            }
            try {
              await writer.add(chunk);
            } on FileSystemException catch (error) {
              failedMessage = isDiskFull(error)
                  ? DownloadErrors.diskFull
                  : DownloadErrors.failed;
              break;
            }
            received += chunk.length;
            onProgress?.call(
              TransferProgress(
                bytesReceived: received,
                totalBytes: total,
                etag: responseEtag,
                lastModified: responseModified,
                resumable: resumable,
              ),
            );
          }
        } on SocketException {
          failedMessage = DownloadErrors.network;
        } on HttpException {
          failedMessage = DownloadErrors.network;
        } on IOException {
          failedMessage = DownloadErrors.network;
        } finally {
          await writer.close();
        }
        if (stopped) {
          return _stopped(
            bytes: received,
            total: total,
            etag: responseEtag,
            lastModified: responseModified,
            resumable: resumable,
          );
        }
        if (failedMessage != null) {
          return _failed(
            failedMessage,
            bytes: received,
            total: total,
            etag: responseEtag,
            lastModified: responseModified,
            resumable: resumable,
          );
        }
        if (total != null && received < total) {
          return _failed(
            DownloadErrors.network,
            bytes: received,
            total: total,
            etag: responseEtag,
            lastModified: responseModified,
            resumable: resumable,
          );
        }
        await destination.commit();
        return EngineResult(
          completed: true,
          stopped: false,
          errorMessage: null,
          bytesReceived: received,
          totalBytes: total ?? received,
          etag: responseEtag,
          lastModified: responseModified,
          resumable: resumable,
        );
      }
      return _failed(DownloadErrors.failed, bytes: received);
    } on SocketException {
      return _failed(DownloadErrors.network, bytes: received);
    } on HttpException {
      return _failed(DownloadErrors.network, bytes: received);
    } on HandshakeException {
      return _failed(DownloadErrors.network, bytes: received);
    } on TlsException {
      return _failed(DownloadErrors.network, bytes: received);
    } finally {
      client.close(force: true);
    }
  }
}

bool isDiskFull(FileSystemException error) {
  final code = error.osError?.errorCode;
  if (code == 28 || code == 112 || code == 39) return true;
  final message = error.osError?.message.toLowerCase() ?? '';
  return message.contains('no space') ||
      message.contains('not enough space') ||
      message.contains('disk full');
}

Future<HttpClientResponse> _send(
  HttpClient client,
  Uri url, {
  required int start,
  String? etag,
  String? lastModified,
}) async {
  final request = await client.getUrl(url);
  if (start > 0) {
    request.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-');
    if (etag != null && etag.isNotEmpty) {
      request.headers.set(HttpHeaders.ifRangeHeader, etag);
    } else if (lastModified != null && lastModified.isNotEmpty) {
      request.headers.set(HttpHeaders.ifRangeHeader, lastModified);
    }
  }
  return request.close();
}

DownloadHeaders _headers(HttpClientResponse response, {required int fallbackStart}) {
  final etag = response.headers.value(HttpHeaders.etagHeader);
  final modified = response.headers.value(HttpHeaders.lastModifiedHeader);
  final disposition = response.headers.value('content-disposition');
  final accept = response.headers.value(HttpHeaders.acceptRangesHeader) ?? '';
  final contentRange = response.headers.value(HttpHeaders.contentRangeHeader);
  final lengthHeader = response.headers.value(HttpHeaders.contentLengthHeader);
  final rangeTotal = _totalFromContentRange(contentRange);
  final contentLength = int.tryParse(lengthHeader ?? '');
  int? total = rangeTotal;
  if (total == null && response.statusCode == HttpStatus.ok) {
    total = contentLength;
  }
  if (total == null &&
      response.statusCode == HttpStatus.partialContent &&
      contentLength != null) {
    total = fallbackStart + contentLength;
  }
  final resumable =
      response.statusCode == HttpStatus.partialContent ||
      accept.toLowerCase().contains('bytes');
  return DownloadHeaders(
    statusCode: response.statusCode,
    etag: etag,
    lastModified: modified,
    contentDisposition: disposition,
    totalBytes: total,
    resumable: resumable,
  );
}

int? _totalFromContentRange(String? header) {
  if (header == null) return null;
  final match = RegExp(r'/(\d+)\s*$').firstMatch(header);
  if (match == null) return null;
  return int.tryParse(match.group(1)!);
}

bool _validatorsMatch({
  required String? storedEtag,
  required String? storedModified,
  required String? responseEtag,
  required String? responseModified,
}) {
  final hasEtag = storedEtag != null && storedEtag.isNotEmpty;
  final hasModified = storedModified != null && storedModified.isNotEmpty;
  if (!hasEtag && !hasModified) return true;
  if (hasEtag && responseEtag != storedEtag) return false;
  if (hasModified && responseModified != storedModified) return false;
  return true;
}

Future<void> _drain(HttpClientResponse response) async {
  try {
    await response.drain<void>();
  } on Object {
    // the server may already have closed the unused body
  }
}

EngineResult _failed(
  String message, {
  required int bytes,
  int? total,
  String? etag,
  String? lastModified,
  bool resumable = false,
}) {
  return EngineResult(
    completed: false,
    stopped: false,
    errorMessage: message,
    bytesReceived: bytes,
    totalBytes: total,
    etag: etag,
    lastModified: lastModified,
    resumable: resumable,
  );
}

EngineResult _stopped({
  required int bytes,
  required int? total,
  required String? etag,
  required String? lastModified,
  required bool resumable,
}) {
  return EngineResult(
    completed: false,
    stopped: true,
    errorMessage: null,
    bytesReceived: bytes,
    totalBytes: total,
    etag: etag,
    lastModified: lastModified,
    resumable: resumable,
  );
}
