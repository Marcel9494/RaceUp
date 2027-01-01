import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/data/helper_models/profile/chart_period.dart';

void main() {
  test('wechselt über den Jahreswechsel hinweg den Monat', () {
    const december = ChartPeriod.month(2026, 12);
    const january = ChartPeriod.month(2027, 1);
    expect(december.next, january);
    expect(january.previous, december);
  });

  test('wechselt beim ganzen Jahr das Jahr', () {
    const year = ChartPeriod.year(2026);
    expect(year.next, const ChartPeriod.year(2027));
    expect(year.previous, const ChartPeriod.year(2025));
  });

  test('erkennt, ob es im Zeitraum Saisons gibt', () {
    final firstSeason = DateTime.utc(2025, 11);
    final lastSeason = DateTime.utc(2026, 4);
    bool isWithin(ChartPeriod period) =>
        period.isWithin(firstSeason, lastSeason);

    expect(isWithin(const ChartPeriod.year(2024)), isFalse);
    expect(isWithin(const ChartPeriod.year(2025)), isTrue);
    expect(isWithin(const ChartPeriod.year(2026)), isTrue);
    expect(isWithin(const ChartPeriod.month(2025, 10)), isFalse);
    expect(isWithin(const ChartPeriod.month(2025, 11)), isTrue);
    expect(isWithin(const ChartPeriod.month(2026, 4)), isTrue);
    expect(isWithin(const ChartPeriod.month(2026, 5)), isFalse);
  });
}
