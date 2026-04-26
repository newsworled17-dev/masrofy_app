import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextTheme lightTextTheme() {
    return TextTheme(
      displayLarge: _style(
        48,
        FontWeight.w700,
        AppColors.textPrimary,
        height: 1.05,
      ),
      displayMedium: _style(
        42,
        FontWeight.w700,
        AppColors.textPrimary,
        height: 1.05,
      ),
      headlineMedium: _style(28, FontWeight.w700, AppColors.textPrimary),
      headlineSmall: _style(22, FontWeight.w700, AppColors.textPrimary),
      titleLarge: _style(20, FontWeight.w700, AppColors.textPrimary),
      titleMedium: _style(16, FontWeight.w600, AppColors.textPrimary),
      titleSmall: _style(14, FontWeight.w700, AppColors.textPrimary),
      bodyLarge: _style(
        16,
        FontWeight.w400,
        AppColors.textSecondary,
        height: 1.55,
      ),
      bodyMedium: _style(
        14,
        FontWeight.w400,
        AppColors.textSecondary,
        height: 1.5,
      ),
      labelLarge: _style(14, FontWeight.w700, AppColors.background),
    );
  }

  static TextTheme darkTextTheme() => lightTextTheme();

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
  }) {
    return GoogleFonts.ibmPlexSansArabic(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: 0,
    );
  }
}
