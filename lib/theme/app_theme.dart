
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const green = Color(0xFF2E6B5E);
  static const orange = Color(0xFFE0835A);
  static const beige = Color(0xFFF0D9B5);
  static const yellow = Color(0xFFF7E58A);
  static const onboardingGreen = Color(0xFF08665E);
  static const onboardingOrange = Color(0xFFF08050);
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,

  fontFamily: GoogleFonts.sen().fontFamily,

  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
    secondary: AppColors.orange,
  ),

  textTheme: TextTheme(
    headlineLarge: GoogleFonts.sen(
      fontSize: 28,
      fontWeight: FontWeight.w800,
    ),

    titleLarge: GoogleFonts.sen(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: AppColors.green,
    ),

    titleMedium: GoogleFonts.sen(
      fontSize: 15,
      fontWeight: FontWeight.w800,
    ),

    bodyLarge: GoogleFonts.sen(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),

    bodyMedium: GoogleFonts.sen(
      fontSize: 13,
      fontWeight: FontWeight.w400,
    ),

    bodySmall: GoogleFonts.sen(
      fontSize: 11,
      fontWeight: FontWeight.w400,
    ),

    labelLarge: GoogleFonts.sen(
      fontSize: 13,
      fontWeight: FontWeight.w700,
    ),

    labelMedium: GoogleFonts.sen(
      fontSize: 11,
      fontWeight: FontWeight.w700,
    ),

    labelSmall: GoogleFonts.sen(
      fontSize: 10,
      fontWeight: FontWeight.w700,
    ),
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.green,
    foregroundColor: Colors.white,
    titleTextStyle: GoogleFonts.sen(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: Colors.white,
    ),
  ),
);
