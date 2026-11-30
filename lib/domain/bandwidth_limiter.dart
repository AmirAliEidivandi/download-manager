class BandwidthLimiter {
  BandwidthLimiter({DateTime Function()? clock, this.wait})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  // tests replace the real delay and move [clock] forward
  final Future<void> Function(Duration duration)? wait;

  int _limitKbps = 0;
  int _bytesPerSecond = 0;
  double _tokens = 0;
  DateTime? _last;
  Future<void> _tail = Future<void>.value();

  int get limitKbps => _limitKbps;

  int get bytesPerSecond => _bytesPerSecond;

  set limitKbps(int value) {
    _limitKbps = value < 0 ? 0 : value;
    bytesPerSecond = _limitKbps == 0 ? 0 : _limitKbps * 1024;
  }

  set bytesPerSecond(int value) {
    final next = value < 0 ? 0 : value;
    _bytesPerSecond = next;
    _tokens = next.toDouble();
    _last = null;
  }

  Future<void> acquire(int bytes) {
    if (bytes <= 0 || _bytesPerSecond <= 0) return Future<void>.value();
    final run = _tail.then((_) => _acquire(bytes));
    _tail = run.catchError((Object _) {});
    return run;
  }

  Future<void> _acquire(int bytes) async {
    var remaining = bytes;
    while (remaining > 0) {
      final rate = _bytesPerSecond;
      if (rate <= 0) return;
      final now = _clock();
      final last = _last;
      if (last != null) {
        final elapsedMs = now.difference(last).inMicroseconds / 1000;
        if (elapsedMs > 0) {
          _tokens += rate * elapsedMs / 1000;
        }
      }
      _last = now;
      final cap = rate.toDouble();
      if (_tokens > cap) _tokens = cap;
      if (_tokens >= 1) {
        final room = _tokens.floor();
        final take = room >= remaining ? remaining : room;
        _tokens -= take;
        remaining -= take;
        if (remaining <= 0) return;
      }
      final missing = (remaining < rate ? remaining : rate) - _tokens;
      final waitMs = (missing * 1000 / rate).ceil().clamp(1, 1000);
      final pause = Duration(milliseconds: waitMs);
      if (wait != null) {
        await wait!(pause);
      } else {
        await Future<void>.delayed(pause);
      }
    }
  }
}
