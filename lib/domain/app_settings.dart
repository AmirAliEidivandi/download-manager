class SaveLocation {
  const SaveLocation({required this.locator, required this.label});

  final String locator;
  final String label;
}

class AppSettings {
  const AppSettings({
    required this.maxConcurrent,
    required this.saveLocator,
    required this.saveLabel,
  });

  static const defaultMaxConcurrent = 3;

  final int maxConcurrent;
  final String? saveLocator;
  final String? saveLabel;

  AppSettings copyWith({
    int? maxConcurrent,
    Object? saveLocator = _unset,
    Object? saveLabel = _unset,
  }) {
    return AppSettings(
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
      saveLocator: saveLocator == _unset
          ? this.saveLocator
          : saveLocator as String?,
      saveLabel: saveLabel == _unset ? this.saveLabel : saveLabel as String?,
    );
  }

  static const _unset = Object();
}

int clampConcurrent(int value) {
  if (value < 1) return 1;
  if (value > 5) return 5;
  return value;
}
