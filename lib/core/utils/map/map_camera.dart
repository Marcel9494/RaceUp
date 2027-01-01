import 'dart:math' as math;
import 'dart:ui';

import '../../../data/helper_models/geo_position.dart';

/// Breite der ganzen Welt bei Zoomstufe 0.
const double _worldSize = 256.0;

/// Näher wäre bei sehr kurzen Strecken nichts mehr zu erkennen.
const double _maxZoom = 17.0;

/// Berechnet Mitte und Zoomstufe, bei denen die ganze Strecke zu sehen ist.
///
/// [size] ist die Größe der Karte, [padding] der Abstand zu ihren Rändern.
({GeoPosition center, double zoom}) fitRoute(
  List<GeoPosition> route, {
  required Size size,
  required double padding,
}) {
  final x = [for (final position in route) _toX(position.longitude)];
  final y = [for (final position in route) _toY(position.latitude)];
  final left = x.reduce(math.min);
  final right = x.reduce(math.max);
  final top = y.reduce(math.min);
  final bottom = y.reduce(math.max);

  final zoom = math.min(
    _zoomFor(right - left, size.width - 2.0 * padding),
    _zoomFor(bottom - top, size.height - 2.0 * padding),
  );
  return (
    center: GeoPosition(
      latitude: _toLatitude((top + bottom) / 2.0),
      longitude: (left + right) / 2.0 * 360.0 - 180.0,
    ),
    zoom: zoom.clamp(0.0, _maxZoom),
  );
}

/// Zoomstufe, bei der [worldFraction] der Weltkarte genau [extent] füllt.
double _zoomFor(double worldFraction, double extent) {
  if (worldFraction <= 0.0) {
    return _maxZoom;
  }
  if (extent <= 0.0) {
    return 0.0;
  }
  return math.log(extent / (_worldSize * worldFraction)) / math.ln2;
}

// Web-Mercator-Projektion wie bei Google Maps, von 0 bis 1.

double _toX(double longitude) => (longitude + 180.0) / 360.0;

double _toY(double latitude) {
  final radians = latitude * math.pi / 180.0;
  return 0.5 -
      math.log(math.tan(math.pi / 4.0 + radians / 2.0)) / (2.0 * math.pi);
}

double _toLatitude(double y) {
  final mercator = (0.5 - y) * 2.0 * math.pi;
  return (2.0 * math.atan(math.exp(mercator)) - math.pi / 2.0) *
      180.0 /
      math.pi;
}
