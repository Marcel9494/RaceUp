import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:race_up/core/utils/formatters/date_formatter.dart';

void main() {
  setUpAll(initializeDateFormatting);

  List<String> shortMonths(String languageCode) => [
    for (var month = 1; month <= DateTime.monthsPerYear; month++)
      formatShortMonth(DateTime.utc(2026, month), Locale(languageCode)),
  ];

  test('kürzt Monate mit einem Punkt ab', () {
    expect(shortMonths('de'), [
      'Jan.', 'Feb.', 'Mär.', 'Apr.', 'Mai', 'Jun.', //
      'Jul.', 'Aug.', 'Sep.', 'Okt.', 'Nov.', 'Dez.',
    ]);
    expect(shortMonths('en').first, 'Jan.');
    expect(shortMonths('en')[4], 'May');
  });
}
