import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryTeal = Color(0xFF235D5F); // Deep teal from image
  static const Color secondaryGold = Color(0xFFC09440); // Gold from image
  static const Color backgroundLight = Color(0xFFF4F7F6); // Light gray background
  static const Color white = Colors.white;
  static const Color textDark = Color(0xFF2D3132);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryTeal,
      fontFamily: 'Cairo', // Using Cairo for better Arabic typography
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        primary: primaryTeal,
        secondary: secondaryGold,
        surface: white,
        background: backgroundLight,
      ),
      scaffoldBackgroundColor: backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: white,
        foregroundColor: primaryTeal,
        centerTitle: false,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryTeal),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.withOpacity(0.1)),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: textDark, fontWeight: FontWeight.bold, fontSize: 24),
        headlineMedium: TextStyle(color: textDark, fontWeight: FontWeight.bold, fontSize: 20),
        titleLarge: TextStyle(color: textDark, fontWeight: FontWeight.w600, fontSize: 18),
        bodyLarge: TextStyle(color: textDark, fontSize: 16),
        bodyMedium: TextStyle(color: textDark, fontSize: 14),
      ),
    );
  }
}

