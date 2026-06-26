import 'package:flutter/material.dart';

class AppColors {
  // Primary purple matching Figma
  static const Color primary = Color(0xFF6B63D8);
  static const Color primaryLight = Color(0xFFEEEDFC);
  static const Color primaryDark = Color(0xFF5850C8);

  // Teal/green for success/rest
  static const Color teal = Color(0xFF43CFBB);
  static const Color tealLight = Color(0xFFE6FAF7);

  // Semantic colors
  static const Color danger = Color(0xFFFF6B6B);
  static const Color dangerLight = Color(0xFFFFEEEE);
  static const Color warning = Color(0xFFF5A623);
  static const Color warningLight = Color(0xFFFFF4E5);
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFFEEF8EE);

  // Backgrounds
  static const Color background = Color(0xFFF4F3FD);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color appBarBg = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF9B9BA8);
  static const Color textHint = Color(0xFFB8B8C8);

  // Nav bar
  static const Color navBg = Color(0xFFFFFFFF);
  static const Color navSelected = Color(0xFF6B63D8);

  // Chart colors
  static const Color chartBlue = Color(0xFF8B85F0);
  static const Color chartPink = Color(0xFFF0A0A0);
  static const Color chartYellow = Color(0xFFFFD166);
  static const Color chartYellowDark = Color(0xFFF4A827);
  static const Color chartGreen = Color(0xFF4ECB71);
  static const Color chartRed = Color(0xFFFF6B6B);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'sans-serif',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.appBarBg,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          iconTheme: IconThemeData(color: AppColors.textPrimary),
        ),
      );
}
