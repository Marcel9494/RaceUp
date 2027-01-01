import 'dart:ui';

import 'package:intl/intl.dart';

/// Formatiert eine Distanz passend zur Sprache, z. B. 1.240 oder 8,2.
String formatDistance(num distance, Locale locale, {int decimalDigits = 0}) {
  return NumberFormat.decimalPatternDigits(
    locale: locale.languageCode,
    decimalDigits: decimalDigits,
  ).format(distance);
}
