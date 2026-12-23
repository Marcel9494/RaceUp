import 'package:flutter/material.dart';

/// Farben der App.
///
/// Dunkles Nachtblau als Grundton, Gelb für alles, was den Läufer selbst
/// betrifft, Grün für den Aufstieg und Hellblau für Clubs.
abstract final class AppColors {
  static const Color background = Color(0xFF0E1730);
  static const Color surface = Color(0xFF18233F);
  static const Color outline = Color(0xFF2F3E64);

  static const Color text = Color(0xFFF4F6FB);
  static const Color mutedText = Color(0xFFAFBAD4);

  static const Color accent = Color(0xFFFFC83D);
  static const Color onAccent = Color(0xFF1B1503);

  static const Color promotion = Color(0xFF3ED598);
  static const Color club = Color(0xFF5BB8FF);
  static const Color error = Color(0xFFFF8A80);
}
