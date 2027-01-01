import 'dart:ui';

import 'package:intl/intl.dart';

/// Formatiert eine Zahl passend zur Sprache, z. B. 1.240 oder 8,2.
String formatNumber(num number, Locale locale, {int decimalDigits = 0}) {
  return NumberFormat.decimalPatternDigits(
    locale: locale.languageCode,
    decimalDigits: decimalDigits,
  ).format(number);
}
