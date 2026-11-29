final _illegalName = RegExp(r'[\x00-\x1F\\/:*?"<>|]');

const _reservedWindowsNames = {
  'CON',
  'PRN',
  'AUX',
  'NUL',
  'COM1',
  'COM2',
  'COM3',
  'COM4',
  'COM5',
  'COM6',
  'COM7',
  'COM8',
  'COM9',
  'LPT1',
  'LPT2',
  'LPT3',
  'LPT4',
  'LPT5',
  'LPT6',
  'LPT7',
  'LPT8',
  'LPT9',
};

String fallbackFileName(String id) => 'download-$id';

String? filenameFromContentDisposition(String? header) {
  if (header == null || header.isEmpty) return null;
  final match = RegExp(
    r'''filename\*\s*=\s*"?(?:UTF-8|utf-8)''([^";]+)''',
    caseSensitive: false,
  ).firstMatch(header);
  if (match == null) return null;
  final encoded = match.group(1)!.trim();
  try {
    return Uri.decodeComponent(encoded);
  } on ArgumentError {
    return encoded;
  }
}

String resolveFileName({
  String? contentDisposition,
  required String url,
  required String id,
}) {
  final fromHeader = filenameFromContentDisposition(contentDisposition);
  final raw = (fromHeader != null && fromHeader.trim().isNotEmpty)
      ? fromHeader
      : _nameFromUrl(url);
  final cleaned = sanitizeFileName(raw ?? '');
  if (cleaned.isEmpty) return fallbackFileName(id);
  return cleaned;
}

String sanitizeFileName(String name) {
  var cleaned = name.replaceAll(_illegalName, '').trim();
  cleaned = cleaned.replaceAll(RegExp(r'[. ]+$'), '');
  if (cleaned.isEmpty) return '';
  final dot = cleaned.indexOf('.');
  final stem = (dot <= 0 ? cleaned : cleaned.substring(0, dot)).toUpperCase();
  // windows rejects these device names
  if (_reservedWindowsNames.contains(stem)) {
    cleaned = '_$cleaned';
  }
  return cleaned;
}

String duplicateSuffix(String fileName, int number) {
  final dot = fileName.lastIndexOf('.');
  if (dot <= 0) return '$fileName ($number)';
  final base = fileName.substring(0, dot);
  final extension = fileName.substring(dot);
  return '$base ($number)$extension';
}

String allocateFileName(String desired, bool Function(String name) exists) {
  if (!exists(desired)) return desired;
  for (var number = 2; number < 10000; number++) {
    final candidate = duplicateSuffix(desired, number);
    if (!exists(candidate)) return candidate;
  }
  throw StateError('no free file name');
}

String? _nameFromUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  final segments = uri.pathSegments.where((segment) => segment.isNotEmpty);
  if (segments.isEmpty) return null;
  return segments.last;
}
