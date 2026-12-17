import 'package:flutter/material.dart';

class BW {
  static const green = Color(0xFF3BA776);
  static const deep = Color(0xFF1F6F4A);
  static const soft = Color(0xFFE8F5EE);
  static const bg = Color(0xFFF7FAF8);
  static const ink = Color(0xFF16231D);
  static const muted = Color(0xFF6B7C73);
  static const amber = Color(0xFFF2A93B);
  static const blue = Color(0xFF4A90D9);
  static const rose = Color(0xFFE5626E);
  static const violet = Color(0xFF7C6BD6);
}

Color tint(Color c, double opacity) => c.withAlpha((opacity * 255).round());

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: BW.green,
    primary: BW.green,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: BW.bg,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700, color: BW.ink),
      titleLarge: TextStyle(fontWeight: FontWeight.w700, color: BW.ink),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, color: BW.ink),
      bodyMedium: TextStyle(color: BW.ink),
      bodySmall: TextStyle(color: BW.muted),
    ),
  );
}

InputDecoration fieldDecoration(String label, {String? hint, String? suffix}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixText: suffix,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: tint(BW.muted, 0.3)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: tint(BW.muted, 0.3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: BW.green, width: 1.6),
    ),
  );
}
