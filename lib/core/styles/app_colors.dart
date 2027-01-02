import 'package:flutter/material.dart';

/// Farben der App.
///
/// Dunkles Design mit neutralen Grautönen. Cyan ist die einzige Signalfarbe
/// und hebt Aktionen, Fortschritt und den Benutzer selbst hervor.
abstract final class AppColors {
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF202020);
  static const Color outline = Color(0xFF3A3A3A);

  static const Color text = Colors.white;
  static const Color mutedText = Color(0xFFB3B3B3);

  static const Color accent = Colors.cyanAccent;
  static const Color onAccent = Colors.black87;

  /// Nur für den Aufstieg in der Liga.
  static const Color promotion = Colors.green;

  /// Nur für Erfolgsmeldungen.
  static const Color success = Colors.greenAccent;
  static const Color error = Colors.redAccent;
}
