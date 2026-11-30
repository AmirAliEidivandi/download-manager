import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/app_settings.dart';
import '../domain/browser_token.dart';
import '../domain/url_parser.dart';

class BrowserDecision {
  const BrowserDecision({required this.status, this.url});

  final int status;
  final String? url;
}

BrowserDecision decideBrowserRequest({
  required String method,
  required String path,
  required String? tokenHeader,
  required String expectedToken,
  required String body,
  String? contentType,
}) {
  if (method.toUpperCase() == 'OPTIONS') {
    return const BrowserDecision(status: 204);
  }
  if (path != '/download') return const BrowserDecision(status: 404);
  if (method.toUpperCase() != 'POST') return const BrowserDecision(status: 405);
  if (!browserTokensMatch(tokenHeader ?? '', expectedToken)) {
    return const BrowserDecision(status: 401);
  }
  final url = _urlFromBody(body, contentType);
  if (url == null || !isHttpUrl(url)) {
    return const BrowserDecision(status: 400);
  }
  return BrowserDecision(status: 200, url: url);
}

String? _urlFromBody(String body, String? contentType) {
  final trimmed = body.trim();
  if (trimmed.isEmpty) return null;
  final mime = contentType?.toLowerCase() ?? '';
  if (mime.contains('application/json') || trimmed.startsWith('{')) {
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) {
        final url = decoded['url'];
        if (url is String) return url.trim();
      }
      return null;
    } on FormatException {
      return null;
    }
  }
  return trimmed;
}

class BrowserBridge {
  BrowserBridge({required this.onUrl, this.port = browserBridgePort});

  final Future<int> Function(List<String> urls) onUrl;
  final int port;
  HttpServer? _server;
  var _token = '';
  var _starting = false;
  bool bindFailed = false;

  bool get listening => _server != null;

  int? get boundPort => _server?.port;

  Future<void> sync(AppSettings settings) async {
    _token = settings.browserToken;
    final shouldListen =
        Platform.isWindows && settings.acceptBrowser && _token.isNotEmpty;
    if (!shouldListen) {
      bindFailed = false;
      await stop();
      return;
    }
    if (_server != null || _starting) return;
    _starting = true;
    try {
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
      bindFailed = false;
      unawaited(_serve(_server!));
    } on SocketException {
      _server = null;
      bindFailed = true;
    } finally {
      _starting = false;
    }
  }

  Future<void> stop() async {
    final server = _server;
    _server = null;
    if (server != null) await server.close(force: true);
  }

  Future<void> _serve(HttpServer server) async {
    try {
      await for (final request in server) {
        await _handle(request);
      }
    } on Object {
      // closing the server ends the loop
    }
  }

  Future<void> _handle(HttpRequest request) async {
    try {
      final body = await _readBody(request);
      if (body == null) {
        await _respond(request, const BrowserDecision(status: 413));
        return;
      }
      final decision = decideBrowserRequest(
        method: request.method,
        path: request.uri.path,
        tokenHeader: request.headers.value(browserTokenHeader),
        expectedToken: _token,
        body: body,
        contentType: request.headers.contentType?.mimeType,
      );
      var status = decision.status;
      var added = 0;
      if (status == 200 && decision.url != null) {
        try {
          added = await onUrl([decision.url!]);
        } on Object {
          status = 500;
        }
      }
      await _respond(request, BrowserDecision(status: status), added: added);
    } on Object {
      try {
        await _respond(request, const BrowserDecision(status: 500));
      } on Object {
        // the client went away
      }
    }
  }

  Future<String?> _readBody(HttpRequest request) async {
    if (request.contentLength > 8192) return null;
    final bytes = <int>[];
    await for (final chunk in request) {
      if (bytes.length + chunk.length > 8192) return null;
      bytes.addAll(chunk);
    }
    return utf8.decode(bytes, allowMalformed: true);
  }

  Future<void> _respond(
    HttpRequest request,
    BrowserDecision decision, {
    int added = 0,
  }) async {
    final response = request.response;
    response.statusCode = decision.status;
    response.headers.set('Access-Control-Allow-Origin', '*');
    response.headers.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    response.headers.set(
      'Access-Control-Allow-Headers',
      'Content-Type, X-Download-Token',
    );
    response.headers.set('Access-Control-Max-Age', '600');
    if (decision.status == 200) {
      response.headers.contentType = ContentType.json;
      response.write(jsonEncode({'added': added}));
    }
    await response.close();
  }
}
