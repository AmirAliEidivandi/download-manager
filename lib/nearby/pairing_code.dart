import 'dart:math';

final _digitMap = {
  '۰': '0',
  '۱': '1',
  '۲': '2',
  '۳': '3',
  '۴': '4',
  '۵': '5',
  '۶': '6',
  '۷': '7',
  '۸': '8',
  '۹': '9',
  '٠': '0',
  '١': '1',
  '٢': '2',
  '٣': '3',
  '٤': '4',
  '٥': '5',
  '٦': '6',
  '٧': '7',
  '٨': '8',
  '٩': '9',
};

String normalizePairingCode(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.trim().runes) {
    final char = String.fromCharCode(rune);
    if (char == ' ' || char == '\u200c' || char == '-') continue;
    buffer.write(_digitMap[char] ?? char);
  }
  return buffer.toString();
}

bool isPairingCode(String value) => RegExp(r'^\d{6}$').hasMatch(value);

bool pairingCodesMatch(String presented, String expected) {
  final left = normalizePairingCode(presented);
  final right = normalizePairingCode(expected);
  if (!isPairingCode(left) || !isPairingCode(right)) return false;
  var difference = 0;
  for (var index = 0; index < left.length; index++) {
    difference |= left.codeUnitAt(index) ^ right.codeUnitAt(index);
  }
  return difference == 0;
}

String newPairingCode(Random random) {
  return random.nextInt(1000000).toString().padLeft(6, '0');
}

bool isDeviceId(String value) {
  if (value.length < 8 || value.length > 80) return false;
  return RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(value);
}

String? cleanDeviceName(String value) {
  final cleaned = value.replaceAll(RegExp(r'[\u0000-\u001F]'), '').trim();
  if (cleaned.isEmpty || cleaned.length > 64) return null;
  return cleaned;
}
