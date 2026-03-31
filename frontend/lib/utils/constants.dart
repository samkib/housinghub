import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF1A3A2E);
  static const primaryLight = Color(0xFF2D5E47);
  static const accent = Color(0xFFE8A838);
  static const accentLight = Color(0xFFFFF3D4);
  static const background = Color(0xFFF5F2EE);
  static const card = Color(0xFFFFFFFF);
  static const danger = Color(0xFFC0392B);
  static const dangerLight = Color(0xFFFDEDEC);
  static const success = Color(0xFF1E8449);
  static const successLight = Color(0xFFEAFAF1);
  static const info = Color(0xFF1A5276);
  static const infoLight = Color(0xFFEBF5FB);
  static const textPrimary = Color(0xFF1C1C1C);
  static const textSecondary = Color(0xFF6B7280);
  static const border = Color(0xFFE5E0D8);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
          surface: AppColors.card,
        ),
        textTheme: GoogleFonts.dmSansTextTheme().copyWith(
          displayLarge:
              GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary),
          displayMedium:
              GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary),
          displaySmall:
              GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary),
          headlineLarge:
              GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary),
          headlineMedium:
              GoogleFonts.dmSerifDisplay(color: AppColors.textPrimary),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.dmSerifDisplay(
            fontSize: 22,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.only(bottom: 10),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 15),
            textStyle:
                GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          labelStyle: GoogleFonts.dmSans(color: AppColors.textSecondary),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.card,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      );
}

class AppConstants {
  static const String baseUrl = 'http://localhost:8000/api';
  static const String tokenKey = 'hh_access_token';
  static const String userKey = 'hh_user';
  // Saved credentials keys
  static const String savedEmailKey = 'hh_saved_email';
  static const String savedPasswordKey = 'hh_saved_password';
}
