import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/download_status.dart';

abstract final class AppColors {
  static const canvas = Color(0xFF0A0908);
  static const sheet = Color(0xFF14110E);
  static const panel = Color(0xFF221C17);
  static const line = Color(0xFF3C342C);
  static const ink = Color(0xFFF6F1E8);
  static const meta = Color(0xFFC4B6A4);
  static const brass = Color(0xFFE6B15A);
  static const brassHover = Color(0xFFF0C56E);
  static const brassInk = Color(0xFF1A140C);
  static const danger = Color(0xFFFFB4A8);
  static const track = Color(0xFF3A3128);
  static const margin = canvas;
  static const field = panel;
  static const hairline = line;
  static const active = brass;
  static const warning = brassHover;
}

abstract final class AppText {
  static const path = TextStyle(
    fontFamily: 'Cascadia Mono',
    fontFamilyFallback: ['Consolas', 'monospace'],
    fontSize: 15,
    height: 1.4,
    color: AppColors.ink,
  );
}

abstract final class AppSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
}

const wideHomeBreakpoint = 880.0;

bool isWideHome(BuildContext context) {
  return MediaQuery.sizeOf(context).width >= wideHomeBreakpoint;
}

double pageGutter(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= wideHomeBreakpoint) return AppSpace.s16;
  return 18;
}

ThemeData buildAppTheme() {
  const ink = AppColors.ink;
  const textStyle = TextStyle(
    fontFamily: 'Vazirmatn',
    color: ink,
    fontSize: 16,
    height: 1.5,
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Vazirmatn',
    scaffoldBackgroundColor: AppColors.sheet,
    canvasColor: AppColors.canvas,
    splashFactory: InkRipple.splashFactory,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.brass,
      onPrimary: AppColors.brassInk,
      secondary: AppColors.brass,
      onSecondary: AppColors.brassInk,
      surface: AppColors.sheet,
      onSurface: ink,
      error: AppColors.danger,
      onError: AppColors.brassInk,
      outline: AppColors.line,
    ),
    dividerColor: AppColors.line,
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(fontFamily: 'Vazirmatn', bodyColor: ink, displayColor: ink)
        .copyWith(
          titleMedium: textStyle.copyWith(
            fontSize: 18,
            height: 1.35,
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: textStyle,
          bodySmall: textStyle.copyWith(fontSize: 14, color: AppColors.meta),
        ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.brass,
      selectionColor: Color(0x55E6B15A),
      selectionHandleColor: AppColors.brass,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sheet,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: AppColors.line)),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(
        fontFamily: 'Vazirmatn',
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return AppColors.panel;
          if (states.contains(WidgetState.hovered)) return AppColors.brassHover;
          return AppColors.brass;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return AppColors.meta;
          return AppColors.brassInk;
        }),
        minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 14),
        ),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
        textStyle: WidgetStatePropertyAll(
          textStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        elevation: const WidgetStatePropertyAll(0),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: Colors.transparent,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        side: const BorderSide(color: AppColors.line),
        shape: const RoundedRectangleBorder(),
        textStyle: textStyle.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: const RoundedRectangleBorder(),
        textStyle: textStyle.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(44, 44),
        fixedSize: const Size(44, 44),
        padding: EdgeInsets.zero,
        side: const BorderSide(color: AppColors.line),
        shape: const RoundedRectangleBorder(),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.panel,
      labelStyle: textStyle.copyWith(color: AppColors.meta),
      hintStyle: textStyle.copyWith(color: AppColors.meta),
      errorStyle: textStyle.copyWith(fontSize: 14, color: AppColors.danger),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: _fieldBorder(AppColors.line),
      enabledBorder: _fieldBorder(AppColors.line),
      focusedBorder: _fieldBorder(AppColors.brass, width: 2),
      errorBorder: _fieldBorder(AppColors.danger),
      focusedErrorBorder: _fieldBorder(AppColors.danger, width: 2),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.brass;
        return Colors.transparent;
      }),
      checkColor: const WidgetStatePropertyAll(AppColors.brassInk),
      side: WidgetStateBorderSide.resolveWith((states) {
        final color = states.contains(WidgetState.disabled)
            ? AppColors.meta
            : AppColors.line;
        return BorderSide(color: color, width: 1.5);
      }),
      shape: const RoundedRectangleBorder(),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.brassInk;
        return AppColors.meta;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.brass;
        return AppColors.panel;
      }),
      trackOutlineColor: const WidgetStatePropertyAll(AppColors.line),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.panel,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      titleTextStyle: textStyle.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      contentTextStyle: textStyle,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: AppColors.brass,
      dragHandleSize: Size(36, 4),
      shape: RoundedRectangleBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: AppColors.brass,
      contentTextStyle: textStyle.copyWith(
        fontSize: 16,
        color: AppColors.brassInk,
        fontWeight: FontWeight.w600,
      ),
      shape: const RoundedRectangleBorder(),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brass,
      linearTrackColor: AppColors.track,
      circularTrackColor: AppColors.track,
    ),
  );
}

OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: color, width: width),
  );
}

Color statusColor(DownloadStatus status) {
  switch (status) {
    case DownloadStatus.downloading:
      return AppColors.brass;
    case DownloadStatus.failed:
      return AppColors.danger;
    case DownloadStatus.queued:
    case DownloadStatus.paused:
    case DownloadStatus.completed:
    case DownloadStatus.canceled:
      return AppColors.ink;
  }
}

Color transferColor(DownloadStatus status) {
  switch (status) {
    case DownloadStatus.failed:
      return AppColors.danger;
    case DownloadStatus.completed:
      return AppColors.ink;
    case DownloadStatus.downloading:
    case DownloadStatus.paused:
    case DownloadStatus.queued:
    case DownloadStatus.canceled:
      return AppColors.brass;
  }
}
