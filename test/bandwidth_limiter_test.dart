import 'package:download_manager/domain/bandwidth_limiter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('files and segments share one budget and zero is unlimited', () async {
    final sleeps = <Duration>[];
    var now = DateTime.utc(2026, 1, 1);
    final limiter = BandwidthLimiter(
      clock: () => now,
      wait: (duration) async {
        sleeps.add(duration);
        now = now.add(duration);
      },
    );
    limiter.limitKbps = 1;
    await limiter.acquire(1024);
    await Future.wait([limiter.acquire(512), limiter.acquire(512)]);
    final waited = sleeps.fold<int>(
      0,
      (sum, duration) => sum + duration.inMilliseconds,
    );
    expect(waited, greaterThanOrEqualTo(900));
    limiter.limitKbps = 0;
    final marked = sleeps.length;
    await limiter.acquire(8000);
    expect(sleeps, hasLength(marked));
  });
}
