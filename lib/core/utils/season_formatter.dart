import 'dart:ui';

import 'package:intl/intl.dart';

/// Formatiert Monat und Jahr, z. B. Dezember 2026.
String formatMonth(DateTime date, Locale locale) =>
    DateFormat.yMMMM(locale.languageCode).format(date);

/// Formatiert nur den Monat in Kurzform, z. B. Dez.
String formatShortMonth(DateTime date, Locale locale) =>
    DateFormat.MMM(locale.languageCode).format(date);
