import 'dart:io';

import '../domain/app_settings.dart';
import '../domain/bandwidth_limiter.dart';
import '../domain/download_errors.dart';
import '../domain/download_segment.dart';
import 'download_destination.dart';

const _userAgent = 'DownloadManager/0.5.0';
const segmentedMinimumBytes = 1024 * 1024;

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
    this.segments = const [],
  });

  final int bytesReceived;
  final int? totalBytes;
  final String? etag;
  final String? lastModified;
  final bool resumable;
  final List<DownloadSegment> segments;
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
    this.segments = const [],
  });

  final bool completed;
  final bool stopped;
  final String? errorMessage;
  final int bytesReceived;
  final int? totalBytes;
  final String? etag;
  final String? lastModified;
  final bool resumable;
  final List<DownloadSegment> segments;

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
    int connections = 1,
    List<DownloadSegment> savedSegments = const [],
    Future<void> Function(List<DownloadSegment> segments)? onSegments,
    BandwidthLimiter? limiter,
    String? userAgent,
    Map<String, String> extraHeaders = const {},
  }) async {
    if (url.scheme != 'http' && url.scheme != 'https') {
      return _failed(DownloadErrors.failed, bytes: 0);
    }
    if (savedSegments.isNotEmpty) {
      final total = savedSegments.fold<int>(
        0,
        (maxEnd, segment) => segment.end > maxEnd ? segment.end : maxEnd,
      );
      return await _downloadSegments(
        url: url,
        segments: [for (final segment in savedSegments) segment],
        totalBytes: total,
        headers: DownloadHeaders(
          statusCode: HttpStatus.partialContent,
          etag: etag,
          lastModified: lastModified,
          contentDisposition: null,
          totalBytes: total,
          resumable: true,
        ),
        openDestination: openDestination,
        etag: etag,
        lastModified: lastModified,
        shouldStop: shouldStop,
        onProgress: onProgress,
        onSegments: onSegments,
        limiter: limiter,
      );
    }
    final wanted = clampConnections(connections);
    if (wanted <= 1 || await partialLength() > 0) {
      return _downloadSingle(
        url: url,
        partialLength: partialLength,
        openDestination: openDestination,
        etag: etag,
        lastModified: lastModified,
        shouldStop: shouldStop,
        onProgress: onProgress,
        limiter: limiter,
        userAgent: userAgent,
        extraHeaders: extraHeaders,
      );
    }
    return _probeOrSegment(
      url: url,
      connections: wanted,
      partialLength: partialLength,
      openDestination: openDestination,
      etag: etag,
      lastModified: lastModified,
      shouldStop: shouldStop,
      onProgress: onProgress,
      onSegments: onSegments,
      limiter: limiter,
    );
  }

  Future<EngineResult> _downloadSingle({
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
    BandwidthLimiter? limiter,
    String? userAgent,
    Map<String, String> extraHeaders = const {},
  }) async {
    if (url.scheme != 'http' && url.scheme != 'https') {
      return _failed(DownloadErrors.failed, bytes: 0);
    }
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 30);
    client.userAgent = userAgent ?? _userAgent;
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
          extraHeaders: extraHeaders,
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
            await _pace(limiter, chunk.length);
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
  Map<String, String> extraHeaders = const {},
}) async {
  final request = await client.getUrl(url);
  extraHeaders.forEach(request.headers.set);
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

DownloadHeaders _headers(
  HttpClientResponse response, {
  required int fallbackStart,
}) {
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
  List<DownloadSegment> segments = const [],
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
    segments: segments,
  );
}

EngineResult _stopped({
  required int bytes,
  required int? total,
  required String? etag,
  required String? lastModified,
  required bool resumable,
  List<DownloadSegment> segments = const [],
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
    segments: segments,
  );
}

typedef _OpenDestination = Future<DownloadDestination> Function(
  DownloadHeaders headers, {
  required bool append,
});

Future<EngineResult> _probeOrSegment({
  required Uri url,
  required int connections,
  required Future<int> Function() partialLength,
  required _OpenDestination openDestination,
  String? etag,
  String? lastModified,
  bool Function()? shouldStop,
  void Function(TransferProgress progress)? onProgress,
  Future<void> Function(List<DownloadSegment> segments)? onSegments,
  BandwidthLimiter? limiter,
}) async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 30);
  client.userAgent = _userAgent;
  try {
    if (shouldStop?.call() ?? false) {
      return _stopped(
        bytes: 0,
        total: null,
        etag: etag,
        lastModified: lastModified,
        resumable: false,
      );
    }
    final request = await client.getUrl(url);
    request.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
    final response = await request.close();
    final code = response.statusCode;
    if (code == HttpStatus.notFound) {
      await _drain(response);
      return _failed(DownloadErrors.notFound, bytes: 0);
    }
    if (code == HttpStatus.forbidden) {
      await _drain(response);
      return _failed(DownloadErrors.forbidden, bytes: 0);
    }
    final headers = _headers(response, fallbackStart: 0);
    if (code == HttpStatus.ok) {
      final destination = await openDestination(headers, append: false);
      await destination.discard();
      return await _consumeSingle(
        response: response,
        destination: destination,
        headers: headers,
        writeStart: 0,
        shouldStop: shouldStop,
        onProgress: onProgress,
        limiter: limiter,
      );
    }
    final span = _parseContentRange(
      response.headers.value(HttpHeaders.contentRangeHeader),
    );
    final eligible =
        code == HttpStatus.partialContent &&
        span != null &&
        span.start == 0 &&
        span.end == 1 &&
        span.total != null &&
        span.total! >= segmentedMinimumBytes;
    if (!eligible) {
      await _drain(response);
      return await _downloadOne(
        url: url,
        partialLength: partialLength,
        openDestination: openDestination,
        etag: headers.etag ?? etag,
        lastModified: headers.lastModified ?? lastModified,
        shouldStop: shouldStop,
        onProgress: onProgress,
        limiter: limiter,
      );
    }
    var count = 0;
    var overflow = false;
    await for (final chunk in response) {
      count += chunk.length;
      if (count > 1) {
        overflow = true;
        break;
      }
    }
    if (overflow || count != 1) {
      return await _downloadOne(
        url: url,
        partialLength: partialLength,
        openDestination: openDestination,
        etag: headers.etag ?? etag,
        lastModified: headers.lastModified ?? lastModified,
        shouldStop: shouldStop,
        onProgress: onProgress,
        limiter: limiter,
      );
    }
    final plan = _planSegments(span.total!, connections);
    if (plan.length < 2) {
      return await _downloadOne(
        url: url,
        partialLength: partialLength,
        openDestination: openDestination,
        etag: headers.etag ?? etag,
        lastModified: headers.lastModified ?? lastModified,
        shouldStop: shouldStop,
        onProgress: onProgress,
        limiter: limiter,
      );
    }
    return await _downloadSegments(
      url: url,
      segments: plan,
      totalBytes: span.total!,
      headers: DownloadHeaders(
        statusCode: HttpStatus.partialContent,
        etag: headers.etag,
        lastModified: headers.lastModified,
        contentDisposition: headers.contentDisposition,
        totalBytes: span.total,
        resumable: true,
      ),
      openDestination: openDestination,
      etag: headers.etag ?? etag,
      lastModified: headers.lastModified ?? lastModified,
      shouldStop: shouldStop,
      onProgress: onProgress,
      onSegments: onSegments,
      limiter: limiter,
    );
  } on SocketException {
    return _failed(DownloadErrors.network, bytes: 0);
  } on HttpException {
    return _failed(DownloadErrors.network, bytes: 0);
  } on HandshakeException {
    return _failed(DownloadErrors.network, bytes: 0);
  } on TlsException {
    return _failed(DownloadErrors.network, bytes: 0);
  } finally {
    client.close(force: true);
  }
}

Future<EngineResult> _downloadOne({
  required Uri url,
  required Future<int> Function() partialLength,
  required _OpenDestination openDestination,
  String? etag,
  String? lastModified,
  bool Function()? shouldStop,
  void Function(TransferProgress progress)? onProgress,
  BandwidthLimiter? limiter,
}) {
  return HttpDownloadEngine().download(
    url: url,
    partialLength: partialLength,
    openDestination: openDestination,
    etag: etag,
    lastModified: lastModified,
    shouldStop: shouldStop,
    onProgress: onProgress,
    connections: 1,
    limiter: limiter,
  );
}

Future<EngineResult> _downloadSegments({
  required Uri url,
  required List<DownloadSegment> segments,
  required int totalBytes,
  required DownloadHeaders headers,
  required _OpenDestination openDestination,
  String? etag,
  String? lastModified,
  bool Function()? shouldStop,
  void Function(TransferProgress progress)? onProgress,
  Future<void> Function(List<DownloadSegment> segments)? onSegments,
  BandwidthLimiter? limiter,
}) async {
  final live = [for (final segment in segments) segment]
    ..sort((a, b) => a.index.compareTo(b.index));
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 30);
  client.userAgent = _userAgent;
  client.maxConnectionsPerHost = live.isEmpty ? 1 : live.length;
  var replaceWithSingle = false;
  EngineResult? result;
  try {
    final anyWritten = live.any((segment) => segment.written > 0);
    final destination = await openDestination(headers, append: anyWritten);
    List<DownloadSegment> snapshot() => [for (final segment in live) segment];
    final responseEtag = headers.etag ?? etag;
    final responseModified = headers.lastModified ?? lastModified;
    void emit() {
      final received = live.fold<int>(
        0,
        (sum, segment) => sum + segment.written,
      );
      onProgress?.call(
        TransferProgress(
          bytesReceived: received,
          totalBytes: totalBytes,
          etag: responseEtag,
          lastModified: responseModified,
          resumable: true,
          segments: snapshot(),
        ),
      );
    }

    await onSegments?.call(snapshot());
    if (shouldStop?.call() ?? false) {
      result = _stopped(
        bytes: live.fold<int>(0, (sum, segment) => sum + segment.written),
        total: totalBytes,
        etag: responseEtag,
        lastModified: responseModified,
        resumable: true,
        segments: snapshot(),
      );
    } else {
      final gate = _SegmentGate();
      await Future.wait([
        for (var index = 0; index < live.length; index++)
          _pumpSegment(
            client: client,
            url: url,
            destination: destination,
            segments: live,
            index: index,
            totalBytes: totalBytes,
            etag: etag,
            lastModified: lastModified,
            shouldStop: shouldStop,
            gate: gate,
            emit: emit,
            limiter: limiter,
          ),
      ]);
      final received = live.fold<int>(
        0,
        (sum, segment) => sum + segment.written,
      );
      if (gate.fallback) {
        await destination.discard();
        await onSegments?.call(const []);
        replaceWithSingle = true;
      } else if (gate.error == null &&
          live.every((segment) => segment.isComplete) &&
          await _segmentsAreOnDisk(destination, live)) {
        try {
          await destination.stitchSegments(live.length);
          await destination.commit();
          result = EngineResult(
            completed: true,
            stopped: false,
            errorMessage: null,
            bytesReceived: totalBytes,
            totalBytes: totalBytes,
            etag: responseEtag,
            lastModified: responseModified,
            resumable: true,
          );
        } on FileSystemException catch (error) {
          result = _failed(
            isDiskFull(error) ? DownloadErrors.diskFull : DownloadErrors.failed,
            bytes: received,
            total: totalBytes,
            etag: responseEtag,
            lastModified: responseModified,
            resumable: true,
            segments: snapshot(),
          );
        }
      } else if (gate.stop || (shouldStop?.call() ?? false)) {
        result = _stopped(
          bytes: received,
          total: totalBytes,
          etag: responseEtag,
          lastModified: responseModified,
          resumable: true,
          segments: snapshot(),
        );
      } else {
        result = _failed(
          gate.error ?? DownloadErrors.network,
          bytes: received,
          total: totalBytes,
          etag: responseEtag,
          lastModified: responseModified,
          resumable: true,
          segments: snapshot(),
        );
      }
    }
  } on SocketException {
    result = _failed(
      DownloadErrors.network,
      bytes: live.fold<int>(0, (sum, segment) => sum + segment.written),
      total: totalBytes,
      etag: headers.etag ?? etag,
      lastModified: headers.lastModified ?? lastModified,
      resumable: true,
      segments: [for (final segment in live) segment],
    );
  } on HttpException {
    result = _failed(
      DownloadErrors.network,
      bytes: live.fold<int>(0, (sum, segment) => sum + segment.written),
      total: totalBytes,
      etag: headers.etag ?? etag,
      lastModified: headers.lastModified ?? lastModified,
      resumable: true,
      segments: [for (final segment in live) segment],
    );
  } on HandshakeException {
    result = _failed(
      DownloadErrors.network,
      bytes: live.fold<int>(0, (sum, segment) => sum + segment.written),
      total: totalBytes,
      etag: headers.etag ?? etag,
      lastModified: headers.lastModified ?? lastModified,
      resumable: true,
      segments: [for (final segment in live) segment],
    );
  } on TlsException {
    result = _failed(
      DownloadErrors.network,
      bytes: live.fold<int>(0, (sum, segment) => sum + segment.written),
      total: totalBytes,
      etag: headers.etag ?? etag,
      lastModified: headers.lastModified ?? lastModified,
      resumable: true,
      segments: [for (final segment in live) segment],
    );
  } finally {
    client.close(force: true);
  }
  if (replaceWithSingle) {
    return await _downloadOne(
      url: url,
      partialLength: () async => 0,
      openDestination: openDestination,
      etag: etag,
      lastModified: lastModified,
      shouldStop: shouldStop,
      onProgress: onProgress,
      limiter: limiter,
    );
  }
  return result ??
      _failed(
        DownloadErrors.failed,
        bytes: 0,
        total: totalBytes,
        etag: headers.etag ?? etag,
        lastModified: headers.lastModified ?? lastModified,
        resumable: true,
        segments: [for (final segment in live) segment],
      );
}

Future<bool> _segmentsAreOnDisk(
  DownloadDestination destination,
  List<DownloadSegment> segments,
) async {
  for (final segment in segments) {
    final onDisk = await destination.segmentLength(segment.index);
    if (onDisk < segment.length) {
      return false;
    }
  }
  return true;
}

Future<void> _pumpSegment({
  required HttpClient client,
  required Uri url,
  required DownloadDestination destination,
  required List<DownloadSegment> segments,
  required int index,
  required int totalBytes,
  required String? etag,
  required String? lastModified,
  required bool Function()? shouldStop,
  required _SegmentGate gate,
  required void Function() emit,
  BandwidthLimiter? limiter,
}) async {
  final initial = segments[index];
  final length = initial.length;
  if (length <= 0 || initial.written >= length) return;
  if (gate.stop || gate.fallback || gate.error != null) return;
  if (shouldStop?.call() ?? false) {
    gate.stop = true;
    return;
  }
  final onDisk = await destination.segmentLength(initial.index);
  final keep = onDisk < initial.written ? onDisk : initial.written;
  if (keep != initial.written) {
    segments[index] = initial.copyWith(written: keep);
    emit();
  }
  final current = segments[index];
  if (current.written >= length) return;
  try {
    final response = await _sendBounded(
      client,
      url,
      start: current.start + current.written,
      endInclusive: current.end - 1,
      etag: etag,
      lastModified: lastModified,
      validators: current.written > 0,
    );
    final code = response.statusCode;
    if (code == HttpStatus.ok ||
        code == HttpStatus.requestedRangeNotSatisfiable) {
      await _drain(response);
      gate.fallback = true;
      return;
    }
    if (code != HttpStatus.partialContent) {
      await _drain(response);
      gate.error ??= switch (code) {
        HttpStatus.notFound => DownloadErrors.notFound,
        HttpStatus.forbidden => DownloadErrors.forbidden,
        _ => DownloadErrors.failed,
      };
      return;
    }
    final span = _parseContentRange(
      response.headers.value(HttpHeaders.contentRangeHeader),
    );
    final responseEtag = response.headers.value(HttpHeaders.etagHeader);
    final responseModified = response.headers.value(
      HttpHeaders.lastModifiedHeader,
    );
    final requestStart = current.start + current.written;
    if (span == null ||
        span.start != requestStart ||
        (span.total != null && span.total != totalBytes) ||
        !_segmentValidatorsOk(
          storedEtag: etag,
          storedModified: lastModified,
          responseEtag: responseEtag,
          responseModified: responseModified,
        )) {
      await _drain(response);
      gate.fallback = true;
      return;
    }
    final writer = await destination.openSegment(
      current.index,
      truncateTo: current.written,
    );
    var written = current.written;
    try {
      await for (final chunk in response) {
        if (gate.stop || gate.fallback || gate.error != null) break;
        if (shouldStop?.call() ?? false) {
          gate.stop = true;
          break;
        }
        final room = length - written;
        if (room <= 0) break;
        final piece = chunk.length > room ? chunk.sublist(0, room) : chunk;
        await _pace(limiter, piece.length);
        if (gate.stop || gate.fallback || gate.error != null) break;
        if (shouldStop?.call() ?? false) {
          gate.stop = true;
          break;
        }
        try {
          await writer.add(piece);
        } on FileSystemException catch (error) {
          gate.error ??= isDiskFull(error)
              ? DownloadErrors.diskFull
              : DownloadErrors.failed;
          break;
        }
        written += piece.length;
        segments[index] = segments[index].copyWith(written: written);
        emit();
      }
    } on SocketException {
      gate.error ??= DownloadErrors.network;
    } on HttpException {
      gate.error ??= DownloadErrors.network;
    } on IOException {
      gate.error ??= DownloadErrors.network;
    } finally {
      await writer.close();
    }
  } on SocketException {
    gate.error ??= DownloadErrors.network;
  } on HttpException {
    gate.error ??= DownloadErrors.network;
  } on HandshakeException {
    gate.error ??= DownloadErrors.network;
  } on TlsException {
    gate.error ??= DownloadErrors.network;
  }
}

Future<EngineResult> _consumeSingle({
  required HttpClientResponse response,
  required DownloadDestination destination,
  required DownloadHeaders headers,
  required int writeStart,
  bool Function()? shouldStop,
  void Function(TransferProgress progress)? onProgress,
  BandwidthLimiter? limiter,
}) async {
  final writer = await destination.openWriter(truncate: true);
  var received = writeStart;
  String? failedMessage;
  var stopped = false;
  try {
    await for (final chunk in response) {
      if (shouldStop?.call() ?? false) {
        stopped = true;
        break;
      }
      await _pace(limiter, chunk.length);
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
          totalBytes: headers.totalBytes,
          etag: headers.etag,
          lastModified: headers.lastModified,
          resumable: headers.resumable,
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
      total: headers.totalBytes,
      etag: headers.etag,
      lastModified: headers.lastModified,
      resumable: headers.resumable,
    );
  }
  if (failedMessage != null) {
    return _failed(
      failedMessage,
      bytes: received,
      total: headers.totalBytes,
      etag: headers.etag,
      lastModified: headers.lastModified,
      resumable: headers.resumable,
    );
  }
  if (headers.totalBytes != null && received < headers.totalBytes!) {
    return _failed(
      DownloadErrors.network,
      bytes: received,
      total: headers.totalBytes,
      etag: headers.etag,
      lastModified: headers.lastModified,
      resumable: headers.resumable,
    );
  }
  await destination.commit();
  return EngineResult(
    completed: true,
    stopped: false,
    errorMessage: null,
    bytesReceived: received,
    totalBytes: headers.totalBytes ?? received,
    etag: headers.etag,
    lastModified: headers.lastModified,
    resumable: headers.resumable,
  );
}

class _SegmentGate {
  String? error;
  bool stop = false;
  bool fallback = false;
}

class _ByteSpan {
  const _ByteSpan(this.start, this.end, this.total);

  final int start;
  final int end;
  final int? total;
}

_ByteSpan? _parseContentRange(String? header) {
  if (header == null) return null;
  final match = RegExp(r'bytes\s+(\d+)\s*-\s*(\d+)\s*/\s*(\d+|\*)')
      .firstMatch(header);
  if (match == null) return null;
  final start = int.parse(match.group(1)!);
  final endInclusive = int.parse(match.group(2)!);
  final rawTotal = match.group(3)!;
  return _ByteSpan(
    start,
    endInclusive + 1,
    rawTotal == '*' ? null : int.parse(rawTotal),
  );
}

List<DownloadSegment> _planSegments(int total, int connections) {
  final count = clampConnections(connections);
  if (total <= 0 || count < 2) return const [];
  final base = total ~/ count;
  if (base <= 0) return const [];
  final segments = <DownloadSegment>[];
  var start = 0;
  for (var index = 0; index < count; index++) {
    final end = index == count - 1 ? total : start + base;
    if (end <= start) break;
    segments.add(
      DownloadSegment(index: index, start: start, end: end, written: 0),
    );
    start = end;
  }
  if (segments.length < 2 || segments.last.end != total) return const [];
  return segments;
}

Future<HttpClientResponse> _sendBounded(
  HttpClient client,
  Uri url, {
  required int start,
  required int endInclusive,
  String? etag,
  String? lastModified,
  required bool validators,
}) async {
  final request = await client.getUrl(url);
  request.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-$endInclusive');
  if (validators) {
    if (etag != null && etag.isNotEmpty) {
      request.headers.set(HttpHeaders.ifRangeHeader, etag);
    } else if (lastModified != null && lastModified.isNotEmpty) {
      request.headers.set(HttpHeaders.ifRangeHeader, lastModified);
    }
  }
  return request.close();
}

Future<void> _pace(BandwidthLimiter? limiter, int bytes) {
  if (limiter == null || bytes <= 0) return Future<void>.value();
  return limiter.acquire(bytes);
}

bool _segmentValidatorsOk({
  required String? storedEtag,
  required String? storedModified,
  required String? responseEtag,
  required String? responseModified,
}) {
  if (storedEtag != null &&
      storedEtag.isNotEmpty &&
      responseEtag != null &&
      responseEtag.isNotEmpty &&
      responseEtag != storedEtag) {
    return false;
  }
  if (storedModified != null &&
      storedModified.isNotEmpty &&
      responseModified != null &&
      responseModified.isNotEmpty &&
      responseModified != storedModified) {
    return false;
  }
  return true;
}
