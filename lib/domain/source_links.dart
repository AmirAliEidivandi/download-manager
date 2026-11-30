import 'filename.dart';
import 'url_parser.dart';

final _videoId = RegExp(r'^[A-Za-z0-9_-]{11}$');
final _magnetPattern = RegExp(
  r'''magnet:\?[^\s<>"'\x00-\x1F]+''',
  caseSensitive: false,
);
final _btih = RegExp(
  r'(?:^|[?&])xt(?:\.\d+)?=urn:btih:([a-zA-Z0-9]+)',
  caseSensitive: false,
);
const _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
const _maxProgressiveHeight = 720;

class ProgressiveCandidate {
  const ProgressiveCandidate({
    required this.height,
    required this.bitrate,
    required this.container,
    required this.url,
    this.totalBytes,
  });

  final int height;
  final int bitrate;
  final String container;
  final Uri url;
  final int? totalBytes;
}

String? youtubeVideoId(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null) return null;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return null;
  final host = uri.host.toLowerCase();
  if (host == 'youtu.be' || host == 'www.youtu.be') {
    if (uri.pathSegments.length != 1) return null;
    return _validVideoId(uri.pathSegments.single);
  }
  if (host != 'youtube.com' &&
      host != 'www.youtube.com' &&
      host != 'm.youtube.com') {
    return null;
  }
  if (uri.path != '/watch') return null;
  return _validVideoId(uri.queryParameters['v']);
}

String? _validVideoId(String? value) {
  if (value == null || !_videoId.hasMatch(value)) return null;
  return value;
}

String canonicalYouTubeUrl(String videoId) {
  return 'https://www.youtube.com/watch?v=$videoId';
}

String? infoHashOf(String value) {
  final trimmed = value.trim();
  if (!trimmed.toLowerCase().startsWith('magnet:?')) return null;
  final match = _btih.firstMatch(trimmed);
  if (match == null) return null;
  return _normalizeInfoHash(match.group(1)!);
}

String? _normalizeInfoHash(String raw) {
  if (RegExp(r'^[a-fA-F0-9]{40}$').hasMatch(raw)) {
    return raw.toLowerCase();
  }
  if (RegExp(r'^[a-zA-Z2-7]{32}$').hasMatch(raw)) {
    return _base32ToHex(raw.toUpperCase());
  }
  return null;
}

String? _base32ToHex(String value) {
  var buffer = 0;
  var bits = 0;
  final bytes = <int>[];
  for (final unit in value.codeUnits) {
    final index = _base32Alphabet.indexOf(String.fromCharCode(unit));
    if (index < 0) return null;
    buffer = (buffer << 5) | index;
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.add((buffer >> bits) & 0xff);
    }
  }
  if (bytes.length != 20) return null;
  return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
}

String? magnetDisplayName(String magnet) {
  final name = Uri.tryParse(magnet.trim())?.queryParameters['dn']?.trim();
  if (name == null || name.isEmpty) return null;
  return name;
}

String linkIdentity(String value) {
  final hash = infoHashOf(value);
  if (hash != null) return 'btih:$hash';
  final video = youtubeVideoId(value);
  if (video != null) return 'yt:$video';
  return value.trim();
}

String displayTarget(String value) {
  final video = youtubeVideoId(value);
  if (video != null) return canonicalYouTubeUrl(video);
  return value.trim();
}

List<String> extractMagnets(String text) {
  final seen = <String>{};
  final magnets = <String>[];
  for (final match in _magnetPattern.allMatches(text)) {
    final magnet = _stripTrailing(match.group(0)!);
    if (infoHashOf(magnet) == null) continue;
    if (seen.add(linkIdentity(magnet))) magnets.add(magnet);
  }
  return magnets;
}

List<String> collectAddTargets(String? text, {required bool torrents}) {
  if (text == null || text.trim().isEmpty) return const [];
  final seen = <String>{};
  final targets = <String>[];
  void add(String raw) {
    if (!torrents && infoHashOf(raw) != null) return;
    final identity = linkIdentity(raw);
    if (!seen.add(identity)) return;
    targets.add(displayTarget(raw));
  }

  for (final url in extractUrls(text)) {
    add(url);
  }
  for (final magnet in extractMagnets(text)) {
    add(magnet);
  }
  return targets;
}

String youtubePlaceholderName(String videoId) {
  final cleaned = sanitizeFileName('video-$videoId.mp4');
  if (cleaned.isEmpty) return 'video-$videoId.mp4';
  return cleaned;
}

String torrentPlaceholderName(String magnet, String id) {
  final cleaned = sanitizeFileName(magnetDisplayName(magnet) ?? '');
  if (cleaned.isNotEmpty) return cleaned;
  final hash = infoHashOf(magnet);
  if (hash != null) return hash;
  return fallbackFileName(id);
}

String titledMp4Name(String title, String videoId) {
  final cleaned = sanitizeFileName(title);
  if (cleaned.isEmpty) return youtubePlaceholderName(videoId);
  if (cleaned.toLowerCase().endsWith('.mp4')) return cleaned;
  return '$cleaned.mp4';
}

ProgressiveCandidate? bestProgressiveMp4(Iterable<ProgressiveCandidate> items) {
  ProgressiveCandidate? best;
  for (final item in items) {
    if (item.container.toLowerCase() != 'mp4') continue;
    if (item.height <= 0 || item.height > _maxProgressiveHeight) continue;
    final scheme = item.url.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') continue;
    if (best == null ||
        item.height > best.height ||
        (item.height == best.height && item.bitrate > best.bitrate)) {
      best = item;
    }
  }
  return best;
}

String _stripTrailing(String value) {
  const trailing = {'.', ',', ')', ']', ';'};
  var end = value.length;
  while (end > 0 && trailing.contains(value[end - 1])) {
    end--;
  }
  return value.substring(0, end);
}
