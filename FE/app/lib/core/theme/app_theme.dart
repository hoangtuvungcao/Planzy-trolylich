import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color seed = Color(0xFF2E7D5A); // forest green tone

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: seed,
    brightness: Brightness.light,
    textTheme: GoogleFonts.montserratTextTheme(),
    scaffoldBackgroundColor: const Color(0xFFF5F7F3),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorSchemeSeed: seed,
    brightness: Brightness.dark,
    textTheme: GoogleFonts.montserratTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    ),
  );

  static const Gradient heroGradient = LinearGradient(
    colors: [Color(0xFF2E7D5A), Color(0xFF52B788), Color(0xFF74C69D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
