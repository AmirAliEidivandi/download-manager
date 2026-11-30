enum DownloadSource {
  http,
  youtube,
  torrent;

  static DownloadSource parse(String value) {
    for (final source in DownloadSource.values) {
      if (source.name == value) return source;
    }
    return DownloadSource.http;
  }
}
