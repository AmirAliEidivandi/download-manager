import 'package:material_ui/material_ui.dart';

import '../domain/download_status.dart';

abstract final class AppColors {
  static const background = Color(0xFFF6F4EF);
  static const text = Color(0xFF1C1B19);
  static const accent = Color(0xFF0F6E56);
  static const danger = Color(0xFF9F2D2D);
  static const warning = Color(0xFF8A5A00);
  static const meta = Color(0xFF5E5A54);
  static const hairline = Color(0x261C1B19);
}

abstract final class AppSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
}

ThemeData buildAppTheme() {
  const text = AppColors.text;
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.light(
      primary: AppColors.accent,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      surface: AppColors.background,
      onSurface: text,
      error: AppColors.danger,
      onError: Colors.white,
    ),
    dividerColor: AppColors.hairline,
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(fontFamily: 'Vazirmatn', bodyColor: text, displayColor: text)
        .copyWith(
          titleMedium: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: text,
          ),
          bodyMedium: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 14,
            color: text,
          ),
          bodySmall: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 12,
            color: AppColors.meta,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: text,
      ),
    ),
  );
}

Color statusColor(DownloadStatus status) {
  switch (status) {
    case DownloadStatus.downloading:
      return AppColors.accent;
    case DownloadStatus.paused:
      return AppColors.warning;
    case DownloadStatus.failed:
      return AppColors.danger;
    case DownloadStatus.queued:
    case DownloadStatus.completed:
    case DownloadStatus.canceled:
      return AppColors.meta;
  }
}
