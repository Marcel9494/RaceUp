import 'dart:ui';

import 'package:intl/intl.dart';

/// Formatiert Monat und Jahr, z. B. Dezember 2026.
String formatMonth(DateTime date, Locale locale) =>
    DateFormat.yMMMM(locale.languageCode).format(date);

/// Formatiert den abgekürzten Monat, z. B. Dez. oder Mai.
String formatShortMonth(DateTime date, Locale locale) {
  final name = DateFormat('LLL', locale.languageCode).format(date);
  final fullName = DateFormat('LLLL', locale.languageCode).format(date);
  // Nur eine Abkürzung bekommt einen Punkt.
  return name == fullName || name.endsWith('.') ? name : '$name.';
}

/// Formatiert das genaue Datum, z. B. 24. Dezember 2026.
String formatDay(DateTime date, Locale locale) =>
    DateFormat.yMMMMd(locale.languageCode).format(date);

/// Formatiert das Datum kurz, z. B. 24.12.2026.
String formatNumericDay(DateTime date, Locale locale) =>
    DateFormat.yMd(locale.languageCode).format(date);

/// Formatiert das genaue Datum mit Wochentag, z. B. Donnerstag, 24. Dezember
/// 2026.
String formatDayWithWeekday(DateTime date, Locale locale) =>
    DateFormat.yMMMMEEEEd(locale.languageCode).format(date);
