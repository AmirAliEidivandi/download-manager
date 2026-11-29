import 'package:download_manager/domain/byte_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats sizes and speeds with persian digits', () {
    expect(
      formatProgress(45 * 1024 * 1024, 120 * 1024 * 1024),
      '۴۵ مگابایت از ۱۲۰ مگابایت',
    );
    expect(formatSpeed(1.2 * 1024 * 1024), '۱\u066B۲ مگابایت بر ثانیه');
    expect(formatByteCount(12), '۱۲ بایت');
  });
}
