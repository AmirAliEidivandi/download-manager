import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/download_status.dart';

abstract final class AppColors {
  static const margin = Color(0xFFE3EBE6);
  static const sheet = Color(0xFFF7FAF8);
  static const field = Color(0xFFEEF3F0);
  static const ink = Color(0xFF1C2822);
  static const meta = Color(0xFF3E5148);
  static const active = Color(0xFF0D6B54);
  static const danger = Color(0xFF8E2F2F);
  static const warning = Color(0xFF7A4E00);
  static const track = Color(0xFFD5DDD8);
  static const hairline = Color(0xFFC5D0CA);
  static const line = Color(0xFF6F847A);
}

abstract final class AppSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
}

double pageGutter(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  final column = width < 720 ? width : 720.0;
  if (column >= 600) return 24;
  return AppSpace.s16;
}

ThemeData buildAppTheme() {
  const ink = AppColors.ink;
  const textStyle = TextStyle(fontFamily: 'Vazirmatn', color: ink);
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: AppColors.sheet,
    canvasColor: AppColors.margin,
    splashFactory: InkRipple.splashFactory,
    colorScheme: const ColorScheme.light(
      primary: AppColors.active,
      onPrimary: Colors.white,
      secondary: AppColors.active,
      onSecondary: Colors.white,
      surface: AppColors.sheet,
      onSurface: ink,
      error: AppColors.danger,
      onError: Colors.white,
      outline: AppColors.line,
    ),
    dividerColor: AppColors.hairline,
    dividerTheme: const DividerThemeData(
      color: AppColors.hairline,
      thickness: 1,
      space: 1,
    ),
  );
  final label = textStyle.copyWith(fontSize: 14, height: 1.4);
  return base.copyWith(
    textTheme: base.textTheme
        .apply(fontFamily: 'Vazirmatn', bodyColor: ink, displayColor: ink)
        .copyWith(
          titleMedium: textStyle.copyWith(
            fontSize: 16,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: label,
          bodySmall: textStyle.copyWith(
            fontSize: 12,
            height: 1.45,
            color: AppColors.meta,
          ),
        ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.active,
      selectionColor: Color(0x330D6B54),
      selectionHandleColor: AppColors.active,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sheet,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.active,
        foregroundColor: Colors.white,
        disabledForegroundColor: AppColors.meta,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: textStyle.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12),
        side: const BorderSide(color: AppColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: label.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s8),
        textStyle: label.copyWith(fontWeight: FontWeight.w500),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 48),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.field,
      labelStyle: label,
      hintStyle: label.copyWith(color: AppColors.meta),
      errorStyle: textStyle.copyWith(fontSize: 12, color: AppColors.danger),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s12,
        vertical: 14,
      ),
      border: _fieldBorder(AppColors.line),
      enabledBorder: _fieldBorder(AppColors.line),
      focusedBorder: _fieldBorder(AppColors.active, width: 2),
      errorBorder: _fieldBorder(AppColors.danger),
      focusedErrorBorder: _fieldBorder(AppColors.danger, width: 2),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.active;
        return Colors.transparent;
      }),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: WidgetStateBorderSide.resolveWith((states) {
        final color = states.contains(WidgetState.disabled)
            ? AppColors.meta
            : AppColors.line;
        return BorderSide(color: color, width: 1.5);
      }),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.sheet,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titleTextStyle: textStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      contentTextStyle: label,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: AppColors.line,
      dragHandleSize: Size(36, 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: AppColors.ink,
      contentTextStyle: textStyle.copyWith(fontSize: 14, color: AppColors.sheet),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.active,
      linearTrackColor: AppColors.track,
      circularTrackColor: AppColors.track,
    ),
  );
}

OutlineInputBorder _fieldBorder(Color color, {double width = 1.5}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: BorderSide(color: color, width: width),
  );
}

Color statusColor(DownloadStatus status) {
  switch (status) {
    case DownloadStatus.downloading:
    case DownloadStatus.completed:
      return AppColors.active;
    case DownloadStatus.paused:
      return AppColors.warning;
    case DownloadStatus.failed:
      return AppColors.danger;
    case DownloadStatus.queued:
    case DownloadStatus.canceled:
      return AppColors.meta;
  }
}
