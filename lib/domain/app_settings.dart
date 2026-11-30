class SaveLocation {
  const SaveLocation({required this.locator, required this.label});

  final String locator;
  final String label;
}

class AppSettings {
  const AppSettings({
    required this.maxConcurrent,
    this.connectionsPerFile = defaultConnectionsPerFile,
    required this.saveLocator,
    required this.saveLabel,
    this.acceptBrowser = false,
    this.browserToken = '',
  });

  static const defaultMaxConcurrent = 3;
  static const defaultConnectionsPerFile = 4;

  final int maxConcurrent;
  final int connectionsPerFile;
  final String? saveLocator;
  final String? saveLabel;
  final bool acceptBrowser;
  final String browserToken;

  AppSettings copyWith({
    int? maxConcurrent,
    int? connectionsPerFile,
    Object? saveLocator = _unset,
    Object? saveLabel = _unset,
    bool? acceptBrowser,
    String? browserToken,
  }) {
    return AppSettings(
      maxConcurrent: maxConcurrent ?? this.maxConcurrent,
      connectionsPerFile: connectionsPerFile ?? this.connectionsPerFile,
      saveLocator: saveLocator == _unset
          ? this.saveLocator
          : saveLocator as String?,
      saveLabel: saveLabel == _unset ? this.saveLabel : saveLabel as String?,
      acceptBrowser: acceptBrowser ?? this.acceptBrowser,
      browserToken: browserToken ?? this.browserToken,
    );
  }

  static const _unset = Object();
}

int clampConcurrent(int value) {
  if (value < 1) return 1;
  if (value > 5) return 5;
  return value;
}

int clampConnections(int value) {
  if (value < 1) return 1;
  if (value > 8) return 8;
  return value;
}

// null in the database means the platform default, which is on for windows
bool resolveAcceptBrowser(bool? stored, {required bool windows}) {
  return stored ?? windows;
}
