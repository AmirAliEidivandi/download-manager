import 'package:download_manager/domain/filename.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prefers utf-8 content disposition filename', () {
    const header =
        "attachment; filename=\"plain.zip\"; filename*=UTF-8''report%20final.pdf";
    expect(
      resolveFileName(
        contentDisposition: header,
        url: 'https://example.com/ignored.bin',
        id: 'abc',
      ),
      'report final.pdf',
    );
  });

  test('decodes a persian filename star', () {
    const header = "attachment; filename*=utf-8''%D9%81%D8%A7%DB%8C%D9%84.zip";
    expect(
      filenameFromContentDisposition(header),
      'فایل.zip',
    );
  });

  test('uses the decoded url segment when the header is absent', () {
    expect(
      resolveFileName(
        url: 'https://cdn.example.com/a/my%20file.zip?x=1',
        id: 'abc',
      ),
      'my file.zip',
    );
  });

  test('falls back to download plus id', () {
    expect(
      resolveFileName(url: 'https://example.com/', id: 'abc'),
      'download-abc',
    );
  });

  test('strips windows-illegal and control characters', () {
    expect(sanitizeFileName('bad:name*?.zip\n'), 'badname.zip');
    expect(sanitizeFileName('con.txt'), '_con.txt');
    expect(sanitizeFileName('trail. '), 'trail');
  });

  test('appends the duplicate suffix before the extension', () {
    final taken = {'file.zip', 'file (2).zip'};
    expect(allocateFileName('file.zip', taken.contains), 'file (3).zip');
    expect(allocateFileName('archive', {'archive'}.contains), 'archive (2)');
  });
}
