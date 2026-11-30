import 'package:download_manager/domain/app_settings.dart';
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

  test('english formatting keeps western digits', () {
    expect(
      formatProgress(
        45 * 1024 * 1024,
        120 * 1024 * 1024,
        language: AppLanguage.en,
      ),
      '45 MB of 120 MB',
    );
    expect(
      formatSpeed(1.2 * 1024 * 1024, language: AppLanguage.en),
      '1.2 MB/s',
    );
    expect(formatByteCount(12, language: AppLanguage.en), '12 B');
    expect(parseSpeedKbps('۱۲۸'), 128);
    expect(parseSpeedKbps('0'), 0);
    expect(parseSpeedKbps('fast'), isNull);
  });
}
