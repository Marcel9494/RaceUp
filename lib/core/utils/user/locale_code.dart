import 'package:flutter/widgets.dart';

final RegExp _countryCodePattern = RegExp(r'^[A-Z]{2}$');

/// Land aus den Geräteeinstellungen, z. B. `AT`.
String? deviceCountryCode() =>
    WidgetsBinding.instance.platformDispatcher.locale.countryCode;

/// Sprache und Land aus den Geräteeinstellungen, z. B. `de_AT`.
///
/// Eine in der App gewählte Sprache [languageCode] hat Vorrang.
String deviceLocaleCode({String? languageCode}) {
  final locale = WidgetsBinding.instance.platformDispatcher.locale;
  return formatLocaleCode(
    Locale(languageCode ?? locale.languageCode, locale.countryCode),
  );
}

/// Verbindet die Sprache (ISO 639) mit dem Land (ISO 3166-1), z. B. `de_AT`.
///
/// Ohne gültiges Land wird nur die Sprache zurückgegeben, z. B. `de`.
String formatLocaleCode(Locale locale) {
  final countryCode = locale.countryCode ?? '';
  return _countryCodePattern.hasMatch(countryCode)
      ? '${locale.languageCode}_$countryCode'
      : locale.languageCode;
}
