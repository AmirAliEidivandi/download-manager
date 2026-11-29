class SpeedEstimator {
  final _samples = <String, List<(DateTime, int)>>{};

  void record(String id, int bytes, DateTime now) {
    final samples = _samples.putIfAbsent(id, () => []);
    samples.add((now, bytes));
    final cutoff = now.subtract(const Duration(seconds: 3));
    samples.removeWhere((sample) => sample.$1.isBefore(cutoff));
  }

  double? bytesPerSecond(String id, DateTime now) {
    final samples = _samples[id];
    if (samples == null || samples.length < 2) return null;
    final elapsed =
        samples.last.$1.difference(samples.first.$1).inMicroseconds / 1000000;
    if (elapsed < 0.2) return null;
    final delta = samples.last.$2 - samples.first.$2;
    if (delta < 0) return null;
    return delta / elapsed;
  }

  void clear(String id) => _samples.remove(id);
}
