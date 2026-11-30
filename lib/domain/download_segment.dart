class DownloadSegment {
  const DownloadSegment({
    required this.index,
    required this.start,
    required this.end,
    required this.written,
  });

  final int index;
  final int start;
  final int end;
  final int written;

  int get length => end - start;

  bool get isComplete => length > 0 && written >= length;

  DownloadSegment copyWith({int? written}) {
    return DownloadSegment(
      index: index,
      start: start,
      end: end,
      written: written ?? this.written,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DownloadSegment &&
        other.index == index &&
        other.start == start &&
        other.end == end &&
        other.written == written;
  }

  @override
  int get hashCode => Object.hash(index, start, end, written);
}
