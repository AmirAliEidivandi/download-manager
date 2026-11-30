import 'dart:io';
import 'dart:typed_data';

import 'package:download_manager/domain/bandwidth_limiter.dart';
import 'package:download_manager/domain/download_errors.dart';
import 'package:download_manager/engine/download_destination.dart';
import 'package:download_manager/engine/http_download_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late HttpDownloadEngine engine;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('download_manager_test');
    engine = HttpDownloadEngine();
  });

  tearDown(() async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  });

  File file(String name) => File('${directory.path}/$name');

  test('downloads a full file', () async {
    final body = 'hello-download'.codeUnits;
    final server = await _serve((request) async {
      request.response.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/octet-stream',
      );
      request.response.headers.set(HttpHeaders.etagHeader, '"v1"');
      request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      request.response.headers.set(
        'content-disposition',
        "attachment; filename*=UTF-8''hello.txt",
      );
      request.response.contentLength = body.length;
      request.response.add(body);
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('full.bin'));
    final result = await engine.download(
      url: server.url,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
    );
    expect(result.completed, isTrue);
    expect(result.etag, '"v1"');
    expect(result.totalBytes, body.length);
    expect(result.resumable, isTrue);
    expect(await file('full.bin').readAsBytes(), body);
    expect(await destination.partialFile.exists(), isFalse);
    expect(result.bytesReceived, body.length);
  });

  test('resumes after an interrupt', () async {
    final body = List<int>.generate(80 * 1024, (index) => index % 256);
    final ranges = <String?>[];
    final server = await _serve((request) async {
      final start = _rangeStart(request);
      ranges.add(request.headers.value(HttpHeaders.rangeHeader));
      request.response.headers.set(HttpHeaders.etagHeader, '"same"');
      request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      request.response.bufferOutput = false;
      if (start == null) {
        request.response.contentLength = body.length;
        for (var index = 0; index < body.length; index += 4096) {
          final end = index + 4096 > body.length ? body.length : index + 4096;
          request.response.add(body.sublist(index, end));
          await request.response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      } else {
        request.response.statusCode = HttpStatus.partialContent;
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-${body.length - 1}/${body.length}',
        );
        request.response.add(body.sublist(start));
      }
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('resume.bin'));
    var stop = false;
    final first = await engine.download(
      url: server.url,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
      shouldStop: () => stop,
      onProgress: (progress) {
        if (progress.bytesReceived >= 20000) stop = true;
      },
    );
    expect(first.stopped, isTrue);
    expect(await destination.partialLength(), greaterThan(0));
    final second = await engine.download(
      url: server.url,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
      etag: first.etag,
      lastModified: first.lastModified,
    );
    expect(second.completed, isTrue);
    expect(ranges.length, greaterThan(1));
    expect(ranges.last, startsWith('bytes='));
    expect(await file('resume.bin').readAsBytes(), body);
    expect(await destination.partialFile.exists(), isFalse);
  });

  test('a server without range replaces the partial file', () async {
    final body = 'abcdefghij'.codeUnits;
    final server = await _serve((request) async {
      request.response.statusCode = HttpStatus.ok;
      request.response.headers.set(
        HttpHeaders.contentLengthHeader,
        '${body.length}',
      );
      request.response.add(body);
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('restart.bin'));
    final writer = await destination.openWriter(truncate: true);
    await writer.add([9, 9, 9]);
    await writer.close();
    final result = await engine.download(
      url: server.url,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async {
        expect(append, isFalse);
        return destination;
      },
      etag: '"old"',
    );
    expect(result.completed, isTrue);
    expect(await file('restart.bin').readAsBytes(), body);
  });

  test('http 404 fails in persian and does not create a file', () async {
    final server = await _serve((request) async {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('missing.bin'));
    var opened = false;
    final result = await engine.download(
      url: server.url,
      partialLength: () async => 0,
      openDestination: (headers, {required bool append}) async {
        opened = true;
        return destination;
      },
    );
    expect(result.failed, isTrue);
    expect(result.errorMessage, DownloadErrors.notFound);
    expect(opened, isFalse);
    expect(await file('missing.bin').exists(), isFalse);
    expect(await destination.partialFile.exists(), isFalse);
  });

  test('downloads one file through several ranges', () async {
    final body = _bytes(2 * 1024 * 1024);
    final ranges = <String>[];
    final server = await _serve((request) async {
      final header = request.headers.value(HttpHeaders.rangeHeader);
      if (header != null) ranges.add(header);
      await _writeRange(request, body);
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('multi.bin'));
    final result = await engine.download(
      url: server.url,
      connections: 4,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
    );
    expect(result.completed, isTrue);
    expect(result.bytesReceived, body.length);
    expect(await file('multi.bin').readAsBytes(), body);
    expect(ranges.where((header) => header == 'bytes=0-0'), isNotEmpty);
    expect(ranges.where((header) => header != 'bytes=0-0'), hasLength(4));
    expect(await destination.partialFile.exists(), isFalse);
    expect(await File('${file('multi.bin').path}.part.0').exists(), isFalse);
  });

  test('pause and resume keeps finished segments', () async {
    final body = _bytes(2 * 1024 * 1024);
    final midpoint = body.length ~/ 2;
    final ranges = <String>[];
    final server = await _serve((request) async {
      final header = request.headers.value(HttpHeaders.rangeHeader);
      if (header != null) ranges.add(header);
      final range = _byteRange(header, body.length);
      request.response.headers.set(HttpHeaders.etagHeader, '"seg"');
      request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      request.response.bufferOutput = false;
      if (range == null) {
        request.response.add(body);
        await request.response.close();
        return;
      }
      request.response.statusCode = HttpStatus.partialContent;
      request.response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes ${range.start}-${range.end - 1}/${body.length}',
      );
      final slow = range.start >= midpoint && range.end - range.start > 1;
      var offset = range.start;
      while (offset < range.end) {
        final step = slow ? 32 * 1024 : range.end - offset;
        final end = offset + step > range.end ? range.end : offset + step;
        request.response.add(body.sublist(offset, end));
        await request.response.flush();
        offset = end;
        if (slow) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('segments.bin'));
    var stop = false;
    final first = await engine.download(
      url: server.url,
      connections: 2,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
      shouldStop: () => stop,
      onProgress: (progress) {
        final finished = progress.segments.any((segment) => segment.isComplete);
        final partial = progress.segments.any(
          (segment) => segment.written > 0 && !segment.isComplete,
        );
        if (finished && partial) stop = true;
      },
    );
    expect(first.stopped, isTrue);
    final done = first.segments.where((segment) => segment.isComplete);
    final partial = first.segments.where((segment) => !segment.isComplete);
    expect(done, hasLength(1));
    expect(partial, hasLength(1));
    expect(partial.single.written, greaterThan(0));
    expect(
      await File('${destination.finalFile.path}.part.${done.single.index}')
          .length(),
      done.single.length,
    );
    final marked = ranges.length;
    final second = await engine.download(
      url: server.url,
      connections: 2,
      savedSegments: first.segments,
      etag: first.etag,
      lastModified: first.lastModified,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
    );
    expect(second.completed, isTrue);
    expect(await file('segments.bin').readAsBytes(), body);
    final resumed = ranges.sublist(marked);
    expect(resumed, isNotEmpty);
    for (final header in resumed) {
      final range = _byteRange(header, body.length);
      expect(range, isNotNull);
      expect(range!.start, greaterThan(midpoint));
    }
    expect(await destination.partialFile.exists(), isFalse);
  });

  test('a server that ignores ranges downloads in one response', () async {
    final body = _bytes(segmentedMinimumBytes + 128);
    var requests = 0;
    final server = await _serve((request) async {
      requests++;
      request.response.statusCode = HttpStatus.ok;
      request.response.headers.contentLength = body.length;
      request.response.add(body);
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('ignored.bin'));
    await File('${destination.finalFile.path}.part.0').writeAsBytes([1, 2, 3]);
    final result = await engine.download(
      url: server.url,
      connections: 8,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async {
        expect(append, isFalse);
        return destination;
      },
    );
    expect(result.completed, isTrue);
    expect(requests, 1);
    expect(await file('ignored.bin').readAsBytes(), body);
    expect(await File('${file('ignored.bin').path}.part.0').exists(), isFalse);
  });

  test('http 404 on a ranged probe fails the task', () async {
    final server = await _serve((request) async {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    });
    addTearDown(server.close);
    final destination = FileDownloadDestination(file('missing-range.bin'));
    var opened = false;
    final result = await engine.download(
      url: server.url,
      connections: 4,
      partialLength: () async => 0,
      openDestination: (headers, {required bool append}) async {
        opened = true;
        return destination;
      },
    );
    expect(result.failed, isTrue);
    expect(result.errorMessage, DownloadErrors.notFound);
    expect(opened, isFalse);
    expect(await file('missing-range.bin').exists(), isFalse);
    expect(await destination.partialFile.exists(), isFalse);
  });

  test('a speed budget is applied to a single response', () async {
    final body = 'hello-download'.codeUnits;
    final server = await _serve((request) async {
      request.response.contentLength = body.length;
      request.response.add(body);
      await request.response.close();
    });
    addTearDown(server.close);
    final limiter = _RecordingLimiter();
    final destination = FileDownloadDestination(file('paced.bin'));
    final result = await engine.download(
      url: server.url,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
      limiter: limiter,
    );
    expect(result.completed, isTrue);
    expect(
      limiter.taken.fold<int>(0, (sum, bytes) => sum + bytes),
      body.length,
    );
  });

  test('segmented downloads share the same speed budget', () async {
    final body = _bytes(segmentedMinimumBytes);
    final server = await _serve((request) => _writeRange(request, body));
    addTearDown(server.close);
    final limiter = _RecordingLimiter();
    final destination = FileDownloadDestination(file('paced-segments.bin'));
    final result = await engine.download(
      url: server.url,
      connections: 2,
      partialLength: destination.partialLength,
      openDestination: (headers, {required bool append}) async => destination,
      limiter: limiter,
    );
    expect(result.completed, isTrue);
    expect(
      limiter.taken.fold<int>(0, (sum, bytes) => sum + bytes),
      body.length,
    );
  });
}

class _RecordingLimiter extends BandwidthLimiter {
  final taken = <int>[];

  @override
  Future<void> acquire(int bytes) async {
    taken.add(bytes);
  }
}

Future<_Probe> _serve(Future<void> Function(HttpRequest request) handle) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    try {
      await handle(request);
    } on Object {
      // the client may close early when a download is interrupted
    }
  });
  return _Probe(server);
}

Uint8List _bytes(int length) {
  final body = Uint8List(length);
  for (var index = 0; index < length; index++) {
    body[index] = index & 0xff;
  }
  return body;
}

Future<void> _writeRange(HttpRequest request, Uint8List body) async {
  final header = request.headers.value(HttpHeaders.rangeHeader);
  final range = _byteRange(header, body.length);
  request.response.headers.set(HttpHeaders.etagHeader, '"multi"');
  request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
  if (range == null) {
    request.response.contentLength = body.length;
    request.response.add(body);
  } else {
    request.response.statusCode = HttpStatus.partialContent;
    request.response.headers.set(
      HttpHeaders.contentRangeHeader,
      'bytes ${range.start}-${range.end - 1}/${body.length}',
    );
    request.response.add(body.sublist(range.start, range.end));
  }
  await request.response.close();
}

({int start, int end})? _byteRange(String? header, int total) {
  if (header == null || header.isEmpty) return null;
  final match = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(header);
  if (match == null) return null;
  final start = int.parse(match.group(1)!);
  final rawEnd = match.group(2)!;
  final endInclusive = rawEnd.isEmpty ? total - 1 : int.parse(rawEnd);
  return (start: start, end: endInclusive + 1);
}

int? _rangeStart(HttpRequest request) {
  final header = request.headers.value(HttpHeaders.rangeHeader);
  if (header == null) return null;
  final match = RegExp(r'bytes=(\d+)-').firstMatch(header);
  if (match == null) return null;
  return int.parse(match.group(1)!);
}

class _Probe {
  _Probe(this.server);

  final HttpServer server;

  Uri get url => Uri.parse('http://127.0.0.1:${server.port}/file');

  Future<void> close() => server.close(force: true);
}
