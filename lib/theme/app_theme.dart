import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF3B38F6);
  static const Color primaryBlueDeep = Color(0xFF3230E8);
  static const Color lavenderTop = Color(0xFFD7DAFA);
  static const Color lavenderMid = Color(0xFFE5E6F6);
  static const Color warmBottom = Color(0xFFEEECE2);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color offWhiteSheet = Color(0xFFFBFBFD);
  static const Color darkText = Color(0xFF151624);
  static const Color secondaryText = Color(0xFF838598);
  static const Color subtleBorder = Color(0xFFECEEF6);
  static const Color starYellow = Color(0xFFF6C644);
  static const Color notificationDot = Color(0xFFEF5A52);
  static const Color priceBoxBg = Color(0xFFF5F6FA);

  // Color swatch options from Specs & Details screen
  static const Color swatchNavy = Color(0xFF1C2D5A);
  static const Color swatchBlack = Color(0xFF1E1F26);
  static const Color swatchGrey = Color(0xFF777982);
  static const Color swatchBronze = Color(0xFFB17B5C);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lavenderTop,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryBlue,
        primary: AppColors.primaryBlue,
        surface: AppColors.surfaceWhite,
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      ),
    );
  }
}
