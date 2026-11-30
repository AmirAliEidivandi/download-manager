import 'package:download_manager/domain/app_settings.dart';
import 'package:download_manager/domain/transfer_time.dart';
import 'package:download_manager/ui/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('remaining time needs a known size and a positive speed', () {
    expect(
      predictedRemaining(
        bytesReceived: 1,
        totalBytes: null,
        bytesPerSecond: 100,
      ),
      isNull,
    );
    expect(
      predictedRemaining(bytesReceived: 1, totalBytes: 100, bytesPerSecond: 0),
      isNull,
    );
    expect(
      predictedRemaining(
        bytesReceived: 1,
        totalBytes: 100,
        bytesPerSecond: null,
      ),
      isNull,
    );
    expect(
      predictedRemaining(
        bytesReceived: 50 * 1024 * 1024,
        totalBytes: 100 * 1024 * 1024,
        bytesPerSecond: 1024 * 1024,
      ),
      const Duration(seconds: 50),
    );
  });

  test('persian completion line uses persian digits', () {
    const copy = AppCopy(AppLanguage.fa);
    final end = DateTime(2026, 11, 30, 14, 32);
    expect(
      copy.finishedLine(end, const Duration(minutes: 3)),
      'تمام‌شده ۱۴:۳۲ · ۳ دقیقه',
    );
    expect(copy.remainingLine(null), 'در حال محاسبه');
    expect(copy.remainingLine(const Duration(minutes: 3)), 'مانده ۳ دقیقه');
  });

  test('english completion line stays in latin digits', () {
    const copy = AppCopy(AppLanguage.en);
    final end = DateTime(2026, 11, 30, 14, 32);
    expect(
      copy.finishedLine(end, const Duration(minutes: 3)),
      'Completed 14:32 · 3 min',
    );
    expect(copy.remainingLine(null), 'Estimating');
    expect(copy.remainingLine(const Duration(seconds: 45)), '45 sec left');
  });
}
