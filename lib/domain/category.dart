const defaultCategoryId = 'general';
const defaultCategoryName = 'عمومی';

class DownloadCategory {
  const DownloadCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final int sortOrder;
}

String? normalizeCategoryName(String raw) {
  final name = raw.trim();
  if (name.isEmpty || name.length > 40) return null;
  return name;
}
