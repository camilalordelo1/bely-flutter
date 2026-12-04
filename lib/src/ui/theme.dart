import 'package:flutter/material.dart';

class BelyTheme {
  // Bely visual identity, aligned with the public landing page.
  static const plum = Color(0xFFDF5B91); // primary pink
  static const lilac = Color(0xFFFFF0F5); // soft rose surface
  static const coral = Color(0xFF6E4A78); // secondary purple
  static const ink = Color(0xFF2E2533);
  static const muted = Color(0xFF786D7C);
  static const cream = Color(0xFFFFFAF8);
  static const line = Color(0xFFF0DFE8);
  static ThemeData get light => ThemeData(
    useMaterial3: true, scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(seedColor: plum, primary: plum, secondary: coral, surface: Colors.white),
    textTheme: const TextTheme(headlineMedium: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.w700, color: ink, height: 1.1, letterSpacing: -0.5),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ink), titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ink),
      bodyMedium: TextStyle(fontSize: 14, color: ink), bodySmall: TextStyle(fontSize: 12, color: muted)),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: line)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: plum, width: 1.5)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15)),
    cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: line))),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: plum, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)))),
    navigationBarTheme: NavigationBarThemeData(indicatorColor: lilac, labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(color: states.contains(WidgetState.selected) ? plum : muted, fontWeight: FontWeight.w600))),
  );
}
