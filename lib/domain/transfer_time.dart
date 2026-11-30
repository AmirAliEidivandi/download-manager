import 'byte_format.dart';

Duration? predictedRemaining({
  required int bytesReceived,
  required int? totalBytes,
  required double? bytesPerSecond,
}) {
  final total = totalBytes;
  final speed = bytesPerSecond;
  if (total == null || total <= 0) return null;
  if (speed == null || speed <= 0 || speed.isNaN) return null;
  final left = total - bytesReceived;
  if (left <= 0) return Duration.zero;
  final seconds = left / speed;
  if (!seconds.isFinite || seconds <= 0) return null;
  final whole = seconds.ceil().clamp(1, 60 * 60 * 24 * 99);
  return Duration(seconds: whole);
}

String formatClock(DateTime time, {required bool persian}) {
  final local = time.toLocal();
  final text =
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  return persian ? toPersianDigits(text) : text;
}

String formatDuration(Duration duration, {required bool persian}) {
  var seconds = duration.inSeconds;
  if (seconds < 0) seconds = 0;
  if (seconds < 60) {
    final n = '$seconds';
    return persian ? '${toPersianDigits(n)} ثانیه' : '$n sec';
  }
  final minutes = seconds ~/ 60;
  if (minutes < 60) {
    final n = '$minutes';
    return persian ? '${toPersianDigits(n)} دقیقه' : '$n min';
  }
  final hours = minutes ~/ 60;
  final remMin = minutes % 60;
  if (remMin == 0) {
    final n = '$hours';
    return persian ? '${toPersianDigits(n)} ساعت' : '$n hr';
  }
  if (persian) {
    return '${toPersianDigits('$hours')} ساعت و ${toPersianDigits('$remMin')} دقیقه';
  }
  return '$hours hr $remMin min';
}
