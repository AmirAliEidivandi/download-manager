class SaveLocation {
  const SaveLocation({required this.locator, required this.label});

  final String locator;
  final String label;
}

enum AppLanguage {
  fa,
  en;

  static AppLanguage parse(String? value) {
    if (value == AppLanguage.en.name) return AppLanguage.en;
    return AppLanguage.fa;
  }
}

class AppSettings {
  const AppSettings({
    required this.maxConcurrent,
    this.connectionsPerFile = defaultConnectionsPerFile,
    required this.saveLocator,
    required this.saveLabel,
    this.speedLimitKbps = 0,
    this.language = AppLanguage.fa,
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

  // 0 means the whole app is unlimited
  final int speedLimitKbps;
  final AppLanguage language;

  AppSettings copyWith({
    int? maxConcurrent,
    int? connectionsPerFile,
    Object? saveLocator = _unset,
    Object? saveLabel = _unset,
    int? speedLimitKbps,
    AppLanguage? language,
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
      speedLimitKbps: speedLimitKbps ?? this.speedLimitKbps,
      language: language ?? this.language,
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

int clampSpeedKbps(int value) {
  if (value < 0) return 0;
  if (value > 1000000) return 1000000;
  return value;
}

int? parseSpeedKbps(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.trim().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_westernDigit[char] ?? char);
  }
  final parsed = int.tryParse(buffer.toString());
  if (parsed == null) return null;
  return clampSpeedKbps(parsed);
}

const _westernDigit = {
  '۰': '0',
  '۱': '1',
  '۲': '2',
  '۳': '3',
  '۴': '4',
  '۵': '5',
  '۶': '6',
  '۷': '7',
  '۸': '8',
  '۹': '9',
  '٠': '0',
  '١': '1',
  '٢': '2',
  '٣': '3',
  '٤': '4',
  '٥': '5',
  '٦': '6',
  '٧': '7',
  '٨': '8',
  '٩': '9',
};

// null in the database means the platform default, which is on for windows
bool resolveAcceptBrowser(bool? stored, {required bool windows}) {
  return stored ?? windows;
}
