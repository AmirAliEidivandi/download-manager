const _persianDigits = {
  '0': '۰',
  '1': '۱',
  '2': '۲',
  '3': '۳',
  '4': '۴',
  '5': '۵',
  '6': '۶',
  '7': '۷',
  '8': '۸',
  '9': '۹',
};

String toPersianDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    if (char == '.') {
      buffer.write('\u066B');
    } else {
      buffer.write(_persianDigits[char] ?? char);
    }
  }
  return buffer.toString();
}

String formatByteCount(num bytes) {
  const units = ['بایت', 'کیلوبایت', 'مگابایت', 'گیگابایت', 'ترابایت'];
  var value = bytes.toDouble();
  if (value.isNaN || value < 0) value = 0;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final number = unit == 0 ? value.round().toString() : _oneDecimal(value);
  return '${toPersianDigits(number)} ${units[unit]}';
}

String formatProgress(int received, int? total) {
  if (total == null || total <= 0) return formatByteCount(received);
  return '${formatByteCount(received)} از ${formatByteCount(total)}';
}

String formatSpeed(double bytesPerSecond) {
  final safe = bytesPerSecond.isNaN || bytesPerSecond < 0 ? 0.0 : bytesPerSecond;
  return '${formatByteCount(safe)} بر ثانیه';
}

String _oneDecimal(double value) {
  final tenths = (value * 10).round();
  final whole = tenths ~/ 10;
  final fraction = tenths.abs() % 10;
  if (fraction == 0) return '$whole';
  return '$whole.$fraction';
}
