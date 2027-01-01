import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/activity/pace_calculator.dart';
import 'package:race_up/core/utils/formatters/distance_formatter.dart';
import 'package:race_up/data/helper_models/settings/distance_unit.dart';
import 'package:race_up/l10n/app_localizations.dart';

void main() {
  final kilometers = DistanceFormatter(
    AppLocalizations(const Locale('de')),
    DistanceUnit.kilometers,
  );
  final miles = DistanceFormatter(
    AppLocalizations(const Locale('en')),
    DistanceUnit.miles,
  );

  test('formatiert Strecken in der gewählten Einheit', () {
    expect(kilometers.formatDistance(8240.0), '8,2 km');
    expect(miles.formatDistance(8240.0), '5.1 mi');
    expect(miles.formatDistance(42195.0, decimalDigits: 2), '26.22 mi');
    expect(
      kilometers.formatDistance(1240000.0, decimalDigits: 0),
      '1.240 km',
    );
  });

  test('formatiert die Pace in der gewählten Einheit', () {
    final pace = calculatePace(const Duration(minutes: 50), 10000.0);
    expect(kilometers.formatPace(pace), '5:00 min/km');
    expect(miles.formatPace(pace), '8:03 min/mi');
    expect(kilometers.formatPace(null), '- min/km');
  });

  test('rundet die Pace auf ganze Sekunden', () {
    // 26:25 auf 4,8 km sind 5:30,2 pro Kilometer.
    final pace = calculatePace(const Duration(seconds: 1585), 4800.0);
    expect(kilometers.formatPaceValue(pace), '5:30');
  });

  test('formatiert die Geschwindigkeit in der gewählten Einheit', () {
    expect(kilometers.formatSpeed(12.0), '12,0 km/h');
    expect(miles.formatSpeed(12.0), '7.5 mph');
  });
}
