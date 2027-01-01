import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/activity/pace_calculator.dart';
import 'package:race_up/core/utils/formatters/run_formatter.dart';

void main() {
  test('formatiert die Dauer mit und ohne Stunden', () {
    expect(formatDuration(const Duration(minutes: 26, seconds: 4)), '26:04');
    expect(
      formatDuration(const Duration(hours: 1, minutes: 5, seconds: 9)),
      '1:05:09',
    );
  });

  test('berechnet die Pace pro Kilometer', () {
    expect(
      formatPace(
        calculatePace(const Duration(minutes: 26, seconds: 24), 4800.0),
      ),
      '5:30',
    );
    expect(formatPace(calculatePace(const Duration(minutes: 5), 0.0)), '-');
  });

  test('berechnet die Geschwindigkeit', () {
    expect(calculateSpeed(const Duration(minutes: 30), 5000.0), 10.0);
    expect(calculateSpeed(Duration.zero, 5000.0), 0.0);
  });

  test('benennt den Lauf nach der Tageszeit', () {
    expect(runTitleKey(DateTime(2026, 12, 27, 7)), 'run_title_morning');
    expect(runTitleKey(DateTime(2026, 12, 27, 12)), 'run_title_midday');
    expect(runTitleKey(DateTime(2026, 12, 27, 15)), 'run_title_afternoon');
    expect(runTitleKey(DateTime(2026, 12, 27, 20)), 'run_title_evening');
    expect(runTitleKey(DateTime(2026, 12, 27, 23)), 'run_title_night');
    expect(runTitleKey(DateTime(2026, 12, 27, 2)), 'run_title_night');
  });
}
