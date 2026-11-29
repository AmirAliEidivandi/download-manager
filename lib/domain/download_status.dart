enum DownloadStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  canceled;

  static DownloadStatus parse(String value) {
    return DownloadStatus.values.firstWhere((status) => status.name == value);
  }
}

bool blocksDuplicateUrl(DownloadStatus status) {
  return status == DownloadStatus.queued ||
      status == DownloadStatus.downloading ||
      status == DownloadStatus.paused;
}
