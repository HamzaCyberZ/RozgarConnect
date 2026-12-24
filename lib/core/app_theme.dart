import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emeraldPrimary,
      brightness: Brightness.light,
    ).copyWith(primary: AppColors.emeraldPrimary);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
      fontFamilyFallback: const ['NotoSansArabic'],
      scaffoldBackgroundColor: AppColors.lightBg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.emerald600,
        selectionColor: AppColors.emerald100,
        selectionHandleColor: AppColors.emerald600,
      ),
    );
  }
}
