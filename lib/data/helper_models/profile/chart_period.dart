import 'package:equatable/equatable.dart';

/// Zeitraum, den ein Diagramm zeigt: ein ganzes Jahr oder ein Monat.
class ChartPeriod extends Equatable {
  final int year;

  /// 1 bis 12 oder `null` für das ganze Jahr.
  final int? month;

  const ChartPeriod.year(this.year) : month = null;

  const ChartPeriod.month(this.year, int this.month);

  bool get isMonth => month != null;

  /// Erster Tag des Zeitraums.
  DateTime get start => DateTime.utc(year, month ?? 1);

  ChartPeriod get previous => _shift(-1);

  ChartPeriod get next => _shift(1);

  /// Ob der Zeitraum Saisons von [firstSeason] bis [lastSeason] enthält.
  bool isWithin(DateTime firstSeason, DateTime lastSeason) {
    return isMonth
        ? !start.isBefore(firstSeason) && !start.isAfter(lastSeason)
        : year >= firstSeason.year && year <= lastSeason.year;
  }

  ChartPeriod _shift(int offset) {
    final month = this.month;
    if (month == null) {
      return ChartPeriod.year(year + offset);
    }
    // DateTime wechselt bei Monat 0 und 13 von selbst das Jahr.
    final shifted = DateTime.utc(year, month + offset);
    return ChartPeriod.month(shifted.year, shifted.month);
  }

  @override
  List<Object?> get props => [year, month];
}
