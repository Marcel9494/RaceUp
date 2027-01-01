import '../../../data/helper_models/activity_split.dart';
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
  final distance = to.distanceInMeters - from.distanceInMeters;

  return [
    for (
      var kilometer = completedKilometers + 1;
      kilometer <= lastKilometer;
      kilometer++
    )
      from.elapsed +
          (to.elapsed - from.elapsed) *
              ((kilometer * _metersPerKilometer - from.distanceInMeters) /
                  distance),
  ];
}

/// Teilt einen Lauf in Kilometer auf.
///
/// [kilometerTimes] ist die Zeit seit dem Start bei jedem vollen Kilometer.
/// Ohne sie ist das Ergebnis leer.
List<ActivitySplit> calculateSplits({
  required List<Duration> kilometerTimes,
  required Duration duration,
  required double distanceInMeters,
}) {
  if (kilometerTimes.isEmpty) {
    return const [];
  }
  final splits = <ActivitySplit>[];
  var previousTime = Duration.zero;
  for (final (index, time) in kilometerTimes.indexed) {
    splits.add(
      ActivitySplit(
        endDistanceInMeters: (index + 1) * _metersPerKilometer,
        elapsed: time,
        pace: time - previousTime,
      ),
    );
    previousTime = time;
  }

  final restDistance =
      distanceInMeters - kilometerTimes.length * _metersPerKilometer;
  if (restDistance >= _minRestDistanceInMeters) {
    splits.add(
      ActivitySplit(
        endDistanceInMeters: distanceInMeters,
        elapsed: duration,
        pace: calculatePace(duration - previousTime, restDistance)!,
        isFullKilometer: false,
      ),
    );
  }
  return splits;
}

/// Gibt den schnellsten vollen Kilometer zurück oder `null`, wenn es keine zwei
/// zum Vergleichen gibt.
ActivitySplit? findFastestKilometer(List<ActivitySplit> splits) {
  final kilometers = splits.where((split) => split.isFullKilometer);
  if (kilometers.length < 2) {
    return null;
  }
  return kilometers.reduce(
    (fastest, split) => split.pace < fastest.pace ? split : fastest,
  );
}
