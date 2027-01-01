import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/league/season_calculator.dart';

void main() {
  test('wechselt die Saison um Mitternacht in mitteleuropäischer Zeit', () {
    // Winterzeit: eine Stunde vor UTC.
    expect(
      seasonStartOf(DateTime.utc(2026, 12, 31, 22, 59)),
      DateTime.utc(2026, 12),
    );
    expect(seasonStartOf(DateTime.utc(2026, 12, 31, 23)), DateTime.utc(2027));

    // Sommerzeit: zwei Stunden vor UTC.
    expect(
      seasonStartOf(DateTime.utc(2026, 6, 30, 21, 59)),
      DateTime.utc(2026, 6),
    );
    expect(seasonStartOf(DateTime.utc(2026, 6, 30, 22)), DateTime.utc(2026, 7));
  });

  test('stellt am letzten Sonntag im März und Oktober um', () {
    // 2026 endet die Sommerzeit am 25. Oktober.
    expect(
      seasonStartOf(DateTime.utc(2026, 10, 31, 22, 30)),
      DateTime.utc(2026, 10),
    );
    // Und sie beginnt am 29. März.
    expect(
      seasonStartOf(DateTime.utc(2026, 3, 31, 22, 30)),
      DateTime.utc(2026, 4),
    );
  });

  test('findet die nächste Saison auch über den Jahreswechsel', () {
    expect(nextSeasonStart(DateTime.utc(2026, 12)), DateTime.utc(2027));
  });
}
