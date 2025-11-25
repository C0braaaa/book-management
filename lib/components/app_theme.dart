import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF40E0D0);  // Turquoise
  static const secondary = Color(0xFF48D1CC); // Medium Turquoise
  static const background1 = Color(0xFF40F5D0); // Bright Turquoise
  static const background2 = Color(0xFF40E0D0); // Turquoise
  static const background3 = Color(0xFF4169E1); // Royal Blue
  static const textPrimary = Color.fromARGB(255, 255, 255, 255); // Đổi thành màu đen
  static const textSecondary = Color.fromARGB(255, 255, 255, 255); // Đổi thành màu đen nhạt
  static const border = Color(0xFFBDBDBD);  // Đổi thành màu xám nhạt
  static const error = Color(0xFFFF5252);   // Red A200
  static const success = Color(0xFF69F0AE);  // Green A200
  static const hint = Color.fromARGB(136, 255, 255, 255);    // Đổi thành màu đen nhạt
  static const textHref = Color.fromARGB(255, 0, 251, 255); // Light Blue
  static const textBlack = Color.fromARGB(255, 0, 0, 0); // Black
  static const hintBlack = Color.fromARGB(135, 63, 49, 49); // Black with opacity

  static const backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF40F5D0), // Bright Turquoise
      Color(0xFF40E0D0), // Turquoise
      Color(0xFF4169E1), // Royal Blue
    ],
    stops: [0.0, 0.5, 1.0],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF40E0D0), // Turquoise
      Color(0xFF4169E1), // Royal Blue
    ],
  );

  static const logoTextGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00F5FF), // Bright Cyan
      Color(0xFF00E5FF), // Light Cyan
      Color(0xFF2196F3), // Light Blue
    ],
    stops: [0.0, 0.5, 1.0],
  );
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background1,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      hintStyle: const TextStyle(color: AppColors.hint),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
    textTheme: GoogleFonts.poppinsTextTheme().copyWith(
      displayLarge: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      displayMedium: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
      ),
      bodyMedium: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 14,
      ),
    ),
  );
}