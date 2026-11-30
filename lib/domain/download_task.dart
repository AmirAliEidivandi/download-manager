import 'category.dart';
import 'download_segment.dart';
import 'download_source.dart';
import 'download_status.dart';

class DownloadTask {
  const DownloadTask({
    required this.id,
    required this.url,
    required this.fileName,
    required this.directory,
    required this.status,
    required this.bytesReceived,
    required this.totalBytes,
    required this.etag,
    required this.lastModified,
    required this.resumable,
    required this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
    this.source = DownloadSource.http,
    this.segments = const [],
    this.categoryId = defaultCategoryId,
    this.queueOrder = 0,
    this.startedAt,
    this.completedAt,
  });

  final String id;
  final String url;
  final String fileName;
  final String directory;
  final DownloadStatus status;
  final int bytesReceived;
  final int? totalBytes;
  final String? etag;
  final String? lastModified;
  final bool resumable;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DownloadSource source;
  final List<DownloadSegment> segments;
  final String categoryId;
  final int queueOrder;
  final DateTime? startedAt;
  final DateTime? completedAt;

  static const _unset = Object();

  DownloadTask copyWith({
    String? id,
    String? url,
    String? fileName,
    String? directory,
    DownloadStatus? status,
    int? bytesReceived,
    Object? totalBytes = _unset,
    Object? etag = _unset,
    Object? lastModified = _unset,
    bool? resumable,
    Object? errorMessage = _unset,
    DateTime? createdAt,
    DateTime? updatedAt,
    DownloadSource? source,
    List<DownloadSegment>? segments,
    String? categoryId,
    int? queueOrder,
    Object? startedAt = _unset,
    Object? completedAt = _unset,
  }) {
    return DownloadTask(
      id: id ?? this.id,
      url: url ?? this.url,
      fileName: fileName ?? this.fileName,
      directory: directory ?? this.directory,
      status: status ?? this.status,
      bytesReceived: bytesReceived ?? this.bytesReceived,
      totalBytes: totalBytes == _unset ? this.totalBytes : totalBytes as int?,
      etag: etag == _unset ? this.etag : etag as String?,
      lastModified: lastModified == _unset
          ? this.lastModified
          : lastModified as String?,
      resumable: resumable ?? this.resumable,
      errorMessage: errorMessage == _unset
          ? this.errorMessage
          : errorMessage as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      source: source ?? this.source,
      segments: segments ?? this.segments,
      categoryId: categoryId ?? this.categoryId,
      queueOrder: queueOrder ?? this.queueOrder,
      startedAt: startedAt == _unset ? this.startedAt : startedAt as DateTime?,
      completedAt: completedAt == _unset
          ? this.completedAt
          : completedAt as DateTime?,
    );
  }
}
