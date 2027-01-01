import 'dart:math' as math;

import '../../../data/helper_models/geo_position.dart';

const double _earthRadiusInMeters = 6371000.0;

/// Berechnet die Luftlinie zwischen zwei Positionen in Metern.
double calculateDistance(GeoPosition from, GeoPosition to) {
  final fromLatitude = _toRadians(from.latitude);
  final toLatitude = _toRadians(to.latitude);
  final latitudeSine = math.sin((toLatitude - fromLatitude) / 2.0);
  final longitudeSine = math.sin(
    _toRadians(to.longitude - from.longitude) / 2.0,
  );
  final haversine =
      latitudeSine * latitudeSine +
      math.cos(fromLatitude) *
          math.cos(toLatitude) *
          longitudeSine *
          longitudeSine;
  return 2.0 * _earthRadiusInMeters * math.asin(math.sqrt(haversine));
}

double _toRadians(double degrees) => degrees * math.pi / 180.0;
