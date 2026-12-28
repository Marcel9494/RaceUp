import 'dart:ui';

import 'package:intl/intl.dart';

/// Formatiert Monat und Jahr, z. B. Dezember 2026.
String formatMonth(DateTime date, Locale locale) =>
    DateFormat.yMMMM(locale.languageCode).format(date);

/// Formatiert nur den Anfangsbuchstaben des Monats, z. B. D.
String formatMonthInitial(DateTime date, Locale locale) =>
    DateFormat('LLLLL', locale.languageCode).format(date);

/// Formatiert das genaue Datum, z. B. 24. Dezember 2026.
String formatDay(DateTime date, Locale locale) =>
    DateFormat.yMMMMd(locale.languageCode).format(date);

/// Formatiert das genaue Datum mit Wochentag, z. B. Donnerstag, 24. Dezember
/// 2026.
String formatDayWithWeekday(DateTime date, Locale locale) =>
    DateFormat.yMMMMEEEEd(locale.languageCode).format(date);
