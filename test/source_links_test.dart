import 'package:download_manager/domain/add_candidates.dart';
import 'package:download_manager/domain/download_status.dart';
import 'package:download_manager/domain/download_task.dart';
import 'package:download_manager/domain/source_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('watch and youtu.be links share one video id', () {
    const id = 'dQw4w9wgVcQ';
    expect(
      youtubeVideoId('https://www.youtube.com/watch?v=$id&list=PL123'),
      id,
    );
    expect(youtubeVideoId('https://youtu.be/$id'), id);
    expect(youtubeVideoId('https://m.youtube.com/watch?v=$id'), id);
    expect(
      displayTarget('https://youtu.be/$id?t=3'),
      'https://www.youtube.com/watch?v=$id',
    );
    expect(
      youtubeVideoId('https://www.youtube.com/playlist?list=PL123'),
      isNull,
    );
    expect(youtubeVideoId('https://example.com/watch?v=$id'), isNull);
  });

  test('magnet infohash accepts hex and base32', () {
    const hex = '0123456789abcdef0123456789abcdef01234567';
    expect(infoHashOf('magnet:?xt=urn:btih:$hex&dn=Demo'), hex);
    expect(infoHashOf('MAGNET:?xt=urn:btih:${hex.toUpperCase()}'), hex);
    final encoded = _encodeBase32([
      for (var byte = 1; byte <= 20; byte++) byte,
    ]);
    final fromBytes = [for (var byte = 1; byte <= 20; byte++) byte]
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    expect(infoHashOf('magnet:?xt=urn:btih:$encoded'), fromBytes);
    expect(
      magnetDisplayName('magnet:?xt=urn:btih:$hex&dn=My%20File'),
      'My File',
    );
  });

  test('best progressive mp4 stays at or below 720p', () {
    final chosen = bestProgressiveMp4([
      ProgressiveCandidate(
        height: 1080,
        bitrate: 4000,
        container: 'mp4',
        url: Uri.parse('https://example.com/1080.mp4'),
      ),
      ProgressiveCandidate(
        height: 720,
        bitrate: 1000,
        container: 'webm',
        url: Uri.parse('https://example.com/720.webm'),
      ),
      ProgressiveCandidate(
        height: 720,
        bitrate: 1500,
        container: 'mp4',
        url: Uri.parse('https://example.com/720.mp4'),
      ),
      ProgressiveCandidate(
        height: 360,
        bitrate: 9000,
        container: 'mp4',
        url: Uri.parse('https://example.com/360.mp4'),
      ),
    ]);
    expect(chosen?.url.toString(), 'https://example.com/720.mp4');
    expect(
      bestProgressiveMp4([
        ProgressiveCandidate(
          height: 1080,
          bitrate: 1,
          container: 'mp4',
          url: Uri.parse('https://example.com/only-high.mp4'),
        ),
      ]),
      isNull,
    );
  });

  test('clipboard keeps a youtube video and a magnet once', () {
    const hash = 'abcdefabcdefabcdefabcdefabcdefabcdefabcd';
    final tasks = [
      DownloadTask(
        id: '1',
        url: 'magnet:?xt=urn:btih:$hash&tr=udp://tracker',
        fileName: 'a',
        directory: 'path:C:/Downloads',
        status: DownloadStatus.paused,
        bytesReceived: 0,
        totalBytes: null,
        etag: null,
        lastModified: null,
        resumable: true,
        errorMessage: null,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    ];
    final model = prepareClipboardAdd(
      'https://youtu.be/abcdefghijk '
      'https://www.youtube.com/watch?v=abcdefghijk '
      'magnet:?xt=urn:btih:$hash '
      'magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567',
      tasks,
    );
    expect(model.candidates.map((item) => (item.url, item.blocked)), [
      ('https://www.youtube.com/watch?v=abcdefghijk', false),
      ('magnet:?xt=urn:btih:$hash', true),
      ('magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567', false),
    ]);
    expect(
      collectAddTargets('magnet:?xt=urn:btih:$hash', torrents: false),
      isEmpty,
    );
  });
}

String _encodeBase32(List<int> bytes) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  var buffer = 0;
  var bits = 0;
  final out = StringBuffer();
  for (final byte in bytes) {
    buffer = (buffer << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.write(alphabet[(buffer >> bits) & 31]);
    }
  }
  if (bits > 0) {
    out.write(alphabet[(buffer << (5 - bits)) & 31]);
  }
  return out.toString();
}
