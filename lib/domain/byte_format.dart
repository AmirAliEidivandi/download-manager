import 'app_settings.dart';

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

String formatByteCount(num bytes, {AppLanguage language = AppLanguage.fa}) {
  final persian = language != AppLanguage.en;
  final units = persian
      ? const ['بایت', 'کیلوبایت', 'مگابایت', 'گیگابایت', 'ترابایت']
      : const ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  if (value.isNaN || value < 0) value = 0;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final number = unit == 0 ? value.round().toString() : _oneDecimal(value);
  final rendered = persian ? toPersianDigits(number) : number;
  return '$rendered ${units[unit]}';
}

String formatProgress(
  int received,
  int? total, {
  AppLanguage language = AppLanguage.fa,
}) {
  if (total == null || total <= 0) {
    return formatByteCount(received, language: language);
  }
  final done = formatByteCount(received, language: language);
  final whole = formatByteCount(total, language: language);
  if (language == AppLanguage.en) return '$done of $whole';
  return '$done از $whole';
}

String formatSpeed(
  double bytesPerSecond, {
  AppLanguage language = AppLanguage.fa,
}) {
  final safe = bytesPerSecond.isNaN || bytesPerSecond < 0
      ? 0.0
      : bytesPerSecond;
  final amount = formatByteCount(safe, language: language);
  if (language == AppLanguage.en) return '$amount/s';
  return '$amount بر ثانیه';
}

String _oneDecimal(double value) {
  final tenths = (value * 10).round();
  final whole = tenths ~/ 10;
  final fraction = tenths.abs() % 10;
  if (fraction == 0) return '$whole';
  return '$whole.$fraction';
}
