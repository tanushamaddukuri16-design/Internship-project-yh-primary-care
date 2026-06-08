import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
      ),

      textTheme: GoogleFonts.interTextTheme(),

      scaffoldBackgroundColor: const Color(
        0xFFF8FAFC,
      ),
    );
  }
}