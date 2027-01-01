import '../../../data/helper_models/activity_split.dart';
import '../../../data/helper_models/settings/distance_unit.dart';
import 'pace_calculator.dart';

const double _metersPerKilometer = 1000.0;

/// Auf einer kürzeren Reststrecke schwankt die Pace zu stark.
const double _minRestDistanceInMeters = 100.0;

/// Zurückgelegte Strecke und Zeit seit dem Start.
typedef RunProgress = ({double distanceInMeters, Duration elapsed});

/// Berechnet, wann der Benutzer zwischen zwei Messungen volle Kilometer
/// erreicht hat.
///
/// Da kaum eine Messung genau auf einem Kilometer liegt, wird dazwischen ein
/// gleichmäßiges Tempo angenommen.
List<Duration> findKilometerTimes(RunProgress from, RunProgress to) {
  final completedKilometers = from.distanceInMeters ~/ _metersPerKilometer;
  final lastKilometer = to.distanceInMeters ~/ _metersPerKilometer;

  return [
    for (
      var kilometer = completedKilometers + 1;
      kilometer <= lastKilometer;
      kilometer++
    )
      _interpolateTime(from, to, kilometer * _metersPerKilometer),
  ];
}

/// Teilt einen Lauf in Kilometer oder Meilen auf, je nach [unit].
///
/// [kilometerTimes] ist die Zeit seit dem Start bei jedem vollen Kilometer.
/// Ohne sie ist das Ergebnis leer.
List<ActivitySplit> calculateSplits({
  required List<Duration> kilometerTimes,
  required Duration duration,
  required double distanceInMeters,
  DistanceUnit unit = DistanceUnit.kilometers,
}) {
  final times = unit == DistanceUnit.kilometers
      ? kilometerTimes
      : _estimateUnitTimes(
          kilometerTimes: kilometerTimes,
          duration: duration,
          distanceInMeters: distanceInMeters,
          unit: unit,
        );
  if (times.isEmpty) {
    return const [];
  }
  final splits = <ActivitySplit>[];
  var previousTime = Duration.zero;
  for (final (index, time) in times.indexed) {
    splits.add(
      ActivitySplit(
        endDistanceInMeters: unit.toMeters(index + 1.0),
        elapsed: time,
        pace: calculatePace(time - previousTime, unit.metersPerUnit)!,
      ),
    );
    previousTime = time;
  }

  final restDistance = distanceInMeters - unit.toMeters(times.length * 1.0);
  if (restDistance >= _minRestDistanceInMeters) {
    splits.add(
      ActivitySplit(
        endDistanceInMeters: distanceInMeters,
        elapsed: duration,
        pace: calculatePace(duration - previousTime, restDistance)!,
        isFullUnit: false,
      ),
    );
  }
  return splits;
}

/// Berechnet die Zeit seit dem Start bei jeder vollen Einheit.
///
/// Gespeichert sind nur die Zeiten der Kilometer. Dazwischen wird wie bei der
/// Aufzeichnung ein gleichmäßiges Tempo angenommen.
List<Duration> _estimateUnitTimes({
  required List<Duration> kilometerTimes,
  required Duration duration,
  required double distanceInMeters,
  required DistanceUnit unit,
}) {
  if (kilometerTimes.isEmpty) {
    return const [];
  }
  final checkpoints = <RunProgress>[
    (distanceInMeters: 0.0, elapsed: Duration.zero),
    for (final (index, time) in kilometerTimes.indexed)
      (distanceInMeters: (index + 1) * _metersPerKilometer, elapsed: time),
    (distanceInMeters: distanceInMeters, elapsed: duration),
  ];

  final times = <Duration>[];
  var next = 1;
  for (
    var target = unit.metersPerUnit;
    target <= distanceInMeters;
    target = unit.toMeters(times.length + 1.0)
  ) {
    while (checkpoints[next].distanceInMeters < target) {
      next++;
    }
    final time = _interpolateTime(
      checkpoints[next - 1],
      checkpoints[next],
      target,
    );
    // Ganze Sekunden, wie bei den gespeicherten Zeiten.
    times.add(
      Duration(
        seconds: (time.inMilliseconds / Duration.millisecondsPerSecond).round(),
      ),
    );
  }
  return times;
}

/// Zeit, zu der die Strecke [distanceInMeters] zwischen zwei Messungen erreicht
/// war.
Duration _interpolateTime(
  RunProgress from,
  RunProgress to,
  double distanceInMeters,
) {
  return from.elapsed +
      (to.elapsed - from.elapsed) *
          ((distanceInMeters - from.distanceInMeters) /
              (to.distanceInMeters - from.distanceInMeters));
}

/// Gibt den schnellsten ganzen Abschnitt zurück oder `null`, wenn es keine zwei
/// zum Vergleichen gibt.
ActivitySplit? findFastestSplit(List<ActivitySplit> splits) {
  final fullSplits = splits.where((split) => split.isFullUnit);
  if (fullSplits.length < 2) {
    return null;
  }
  return fullSplits.reduce(
    (fastest, split) => split.pace < fastest.pace ? split : fastest,
  );
}
