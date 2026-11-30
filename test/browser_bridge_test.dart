import 'dart:convert';
import 'dart:io';

import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/browser_token.dart';
import 'package:download_manager/platform/browser_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('requests without the shared token are rejected', () {
    const expected = 'abc123';
    expect(
      decideBrowserRequest(
        method: 'POST',
        path: '/download',
        tokenHeader: null,
        expectedToken: expected,
        body: '{"url":"https://example.com/a.zip"}',
        contentType: 'application/json',
      ).status,
      401,
    );
    expect(
      decideBrowserRequest(
        method: 'POST',
        path: '/download',
        tokenHeader: 'other',
        expectedToken: expected,
        body: 'https://example.com/a.zip',
      ).status,
      401,
    );
    expect(browserTokensMatch('abc123', 'abc123'), isTrue);
    expect(browserTokensMatch('', 'abc123'), isFalse);
    expect(browserTokensMatch('abc123', ''), isFalse);
  });

  test('a matching token accepts one http url', () {
    final decision = decideBrowserRequest(
      method: 'POST',
      path: '/download',
      tokenHeader: 'abc123',
      expectedToken: 'abc123',
      body: '{"url":"https://example.com/a.zip"}',
      contentType: 'application/json',
    );
    expect(decision.status, 200);
    expect(decision.url, 'https://example.com/a.zip');
    expect(
      decideBrowserRequest(
        method: 'POST',
        path: '/download',
        tokenHeader: 'abc123',
        expectedToken: 'abc123',
        body: '{"url":"ftp://example.com/a"}',
        contentType: 'application/json',
      ).status,
      400,
    );
    expect(
      decideBrowserRequest(
        method: 'OPTIONS',
        path: '/download',
        tokenHeader: null,
        expectedToken: 'abc123',
        body: '',
      ).status,
      204,
    );
  });

  test('the loopback bridge queues a url only with the header', () async {
    final received = <String>[];
    final bridge = BrowserBridge(
      onUrl: (urls) async {
        received.addAll(urls);
        return urls.length;
      },
      port: 0,
    );
    final client = HttpClient();
    try {
      await bridge.sync(
        const AppSettings(
          maxConcurrent: 1,
          saveLocator: null,
          saveLabel: null,
          acceptBrowser: true,
          browserToken: 'secret-token',
        ),
      );
      final port = bridge.boundPort;
      expect(port, isNotNull);

      Future<int> post({
        String? token,
        String body = '{"url":"https://example.com/a.zip"}',
      }) async {
        final request = await client.postUrl(
          Uri.parse('http://127.0.0.1:$port/download'),
        );
        if (token != null) {
          request.headers.set(browserTokenHeader, token);
        }
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(body));
        final response = await request.close();
        await response.drain<void>();
        return response.statusCode;
      }

      expect(await post(), 401);
      expect(received, isEmpty);
      expect(await post(token: 'nope'), 401);
      expect(await post(token: 'secret-token'), 200);
      expect(received, ['https://example.com/a.zip']);

      await bridge.sync(
        const AppSettings(
          maxConcurrent: 1,
          saveLocator: null,
          saveLabel: null,
          acceptBrowser: false,
          browserToken: 'secret-token',
        ),
      );
      expect(bridge.listening, isFalse);
    } finally {
      client.close(force: true);
      await bridge.stop();
    }
  }, skip: !Platform.isWindows);
}
