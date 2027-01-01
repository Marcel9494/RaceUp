import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/user/locale_code.dart';

void main() {
  test('verbindet Sprache und Land', () {
    expect(formatLocaleCode(const Locale('de', 'AT')), 'de_AT');
    expect(formatLocaleCode(const Locale('de', 'DE')), 'de_DE');
  });

  test('lässt ein fehlendes oder ungültiges Land weg', () {
    expect(formatLocaleCode(const Locale('de')), 'de');
    expect(formatLocaleCode(const Locale('es', '419')), 'es');
  });
}
