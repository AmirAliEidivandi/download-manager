final _urlPattern = RegExp(
  r'''https?://[^\s<>"'\x00-\x1F]+''',
  caseSensitive: false,
);

const _trailingPunctuation = {'.', ',', ')', ']', ';'};

List<String> extractUrls(String text) {
  final seen = <String>{};
  final urls = <String>[];
  for (final match in _urlPattern.allMatches(text)) {
    final normalized = _normalizeUrl(_stripTrailing(match.group(0)!));
    if (!isHttpUrl(normalized)) continue;
    if (seen.add(normalized)) urls.add(normalized);
  }
  return urls;
}

bool isHttpUrl(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  return uri.host.isNotEmpty;
}

String _stripTrailing(String url) {
  var end = url.length;
  while (end > 0 && _trailingPunctuation.contains(url[end - 1])) {
    end--;
  }
  return url.substring(0, end);
}

String _normalizeUrl(String url) {
  return url.replaceFirstMapped(
    RegExp(r'^https?', caseSensitive: false),
    (match) => match.group(0)!.toLowerCase(),
  );
}
