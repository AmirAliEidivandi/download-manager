import 'package:download_manager/domain/add_candidates.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:download_manager/domain/url_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('extracts, dedupes, and strips trailing punctuation', () {
    const text = '''
ببین https://example.com/a.zip, و https://example.com/b
دوباره https://example.com/a.zip
(https://example.com/c)
پایان https://example.com/d];
نقطه https://example.com/e.
ftp://example.com/skip
''';
    expect(extractUrls(text), [
      'https://example.com/a.zip',
      'https://example.com/b',
      'https://example.com/c',
      'https://example.com/d',
      'https://example.com/e',
    ]);
  });

  test('empty text has no urls', () {
    expect(extractUrls('   '), isEmpty);
    expect(extractUrls('لینکی اینجا نیست'), isEmpty);
  });

  test('blocked urls stay unselected and completed urls stay selectable', () {
    final tasks = [
      _task('1', 'https://example.com/queued', DownloadStatus.queued),
      _task('2', 'https://example.com/done', DownloadStatus.completed),
      _task('3', 'https://example.com/paused', DownloadStatus.paused),
      _task('4', 'https://example.com/failed', DownloadStatus.failed),
    ];
    final model = prepareClipboardAdd(
      'https://example.com/queued https://example.com/done '
      'https://example.com/paused https://example.com/failed '
      'https://example.com/new',
      tasks,
    );
    expect(model.nothingFound, isFalse);
    expect(model.candidates.map((item) => (item.url, item.blocked, item.selected)), [
      ('https://example.com/queued', true, false),
      ('https://example.com/done', false, true),
      ('https://example.com/paused', true, false),
      ('https://example.com/failed', false, true),
      ('https://example.com/new', false, true),
    ]);
  });

  test('clipboard without a url is an empty sheet', () {
    final model = prepareClipboardAdd('سلام', const []);
    expect(model.nothingFound, isTrue);
    expect(model.candidates, isEmpty);
  });
}

DownloadTask _task(String id, String url, DownloadStatus status) {
  final time = DateTime.utc(2026, 1, 1);
  return DownloadTask(
    id: id,
    url: url,
    fileName: '$id.bin',
    directory: 'path:C:/Downloads',
    status: status,
    bytesReceived: 0,
    totalBytes: null,
    etag: null,
    lastModified: null,
    resumable: false,
    errorMessage: null,
    createdAt: time,
    updatedAt: time,
  );
}
