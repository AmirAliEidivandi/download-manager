import 'dart:io';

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
      request.response.headers.set(HttpHeaders.contentTypeHeader, 'application/octet-stream');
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
      request.response.headers.set(HttpHeaders.contentLengthHeader, '${body.length}');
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
}

Future<_Probe> _serve(
  Future<void> Function(HttpRequest request) handle,
) async {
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
