import 'dart:io';

import 'package:download_manager/platform/clipboard_history.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('winrt clipboard history answers without hanging', () async {
    final snapshot = await readClipboardHistory().timeout(
      const Duration(seconds: 8),
    );
    expect(
      snapshot.access,
      anyOf(ClipboardHistoryAccess.ready, ClipboardHistoryAccess.disabled),
      reason: snapshot.detail,
    );
    if (snapshot.access == ClipboardHistoryAccess.ready) {
      expect(snapshot.texts, isA<List<String>>());
    }
  }, skip: !Platform.isWindows);
}
