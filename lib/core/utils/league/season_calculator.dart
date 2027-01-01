// Eine Saison dauert einen Kalendermonat in mitteleuropäischer Zeit, egal in
// welcher Zeitzone sich der Benutzer befindet.

/// Erster Tag der Saison, in der [moment] liegt.
DateTime seasonStartOf(DateTime moment) {
  final day = seasonDayOf(moment);
  return DateTime.utc(day.year, day.month);
}

/// Kalendertag, zu dem [moment] in einer Saison zählt.
DateTime seasonDayOf(DateTime moment) {
  final utc = moment.toUtc();
  final local = utc.add(Duration(hours: _isSummerTime(utc) ? 2 : 1));
  return DateTime.utc(local.year, local.month, local.day);
}

/// Erster Tag der Saison, die auf [seasonStart] folgt.
DateTime nextSeasonStart(DateTime seasonStart) =>
    DateTime.utc(seasonStart.year, seasonStart.month + 1);

/// Die Sommerzeit gilt vom letzten Sonntag im März bis zum letzten Sonntag im
/// Oktober, jeweils ab 1 Uhr UTC.
bool _isSummerTime(DateTime utc) {
  final start = _lastSundayOf(utc.year, DateTime.march);
  final end = _lastSundayOf(utc.year, DateTime.october);
  return !utc.isBefore(start) && utc.isBefore(end);
}

DateTime _lastSundayOf(int year, int month) {
  final lastDay = DateTime.utc(year, month + 1, 0, 1);
  return DateTime.utc(
    year,
    month,
    lastDay.day - lastDay.weekday % DateTime.sunday,
    1,
  );
}
