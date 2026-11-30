import 'dart:convert';
import 'dart:math';

const browserBridgePort = 17841;
const browserTokenHeader = 'x-download-token';

String generateBrowserToken([Random? random]) {
  final source = random ?? Random.secure();
  final buffer = StringBuffer();
  for (var index = 0; index < 32; index++) {
    buffer.write(source.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}

bool browserTokensMatch(String provided, String expected) {
  if (expected.isEmpty) return false;
  final left = utf8.encode(provided);
  final right = utf8.encode(expected);
  if (left.length != right.length) return false;
  var diff = 0;
  for (var index = 0; index < left.length; index++) {
    diff |= left[index] ^ right[index];
  }
  return diff == 0;
}
