import '../../../data/helper_models/recording/track_point.dart';
import '../map/geo_distance.dart';

/// Darunter ist die Ortung zu ungenau, um eine Pace zu berechnen.
const double _minDistanceForCurrentPace = 15.0;

/// Berechnet die Zeit pro Kilometer oder `null`, wenn es keine Strecke gibt.
Duration? calculatePace(Duration duration, double distanceInMeters) {
  if (distanceInMeters <= 0.0) {
    return null;
  }
  return Duration(
    seconds: (duration.inSeconds * 1000.0 / distanceInMeters).round(),
  );
}

/// Berechnet die Geschwindigkeit in km/h.
double calculateSpeed(Duration duration, double distanceInMeters) {
  if (duration <= Duration.zero) {
    return 0.0;
  }
  return distanceInMeters / 1000.0 / (duration.inSeconds / 3600.0);
}

/// Berechnet die aktuelle Pace aus den zuletzt aufgezeichneten Punkten.
Duration? calculateCurrentPace(List<TrackPoint> recentPoints) {
  var distance = 0.0;
  for (var index = 1; index < recentPoints.length; index++) {
    distance += calculateDistance(
      recentPoints[index - 1].position,
      recentPoints[index].position,
    );
  }
  if (distance < _minDistanceForCurrentPace) {
    return null;
  }
  return calculatePace(
    recentPoints.last.recordedAt.difference(recentPoints.first.recordedAt),
    distance,
  );
}
