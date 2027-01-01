import '../../../data/helper_models/geo_position.dart';

// Speichert Strecken als „Encoded Polyline“ von Google. Der Text enthält nur
// die Abstände zwischen den Punkten und braucht daher wenige Zeichen je Punkt.
// Format: https://developers.google.com/maps/documentation/utilities/polylinealgorithm

/// 5 Nachkommastellen entsprechen einer Genauigkeit von etwa einem Meter.
const double _precision = 1e5;

/// Der kleinste Wert, damit nur druckbare Zeichen entstehen.
const int _charOffset = 63;

String encodeRoute(List<GeoPosition> route) {
  final buffer = StringBuffer();
  var previousLatitude = 0;
  var previousLongitude = 0;
  for (final position in route) {
    final latitude = (position.latitude * _precision).round();
    final longitude = (position.longitude * _precision).round();
    _writeValue(buffer, latitude - previousLatitude);
    _writeValue(buffer, longitude - previousLongitude);
    previousLatitude = latitude;
    previousLongitude = longitude;
  }
  return buffer.toString();
}

List<GeoPosition> decodeRoute(String encodedRoute) {
  final route = <GeoPosition>[];
  var index = 0;
  var latitude = 0;
  var longitude = 0;

  int readValue() {
    var value = 0;
    var shift = 0;
    int chunk;
    do {
      chunk = encodedRoute.codeUnitAt(index++) - _charOffset;
      value |= (chunk & 0x1f) << shift;
      shift += 5;
    } while (chunk >= 0x20);
    return value.isOdd ? ~(value >> 1) : value >> 1;
  }

  while (index < encodedRoute.length) {
    latitude += readValue();
    longitude += readValue();
    route.add(
      GeoPosition(
        latitude: latitude / _precision,
        longitude: longitude / _precision,
      ),
    );
  }
  return route;
}

void _writeValue(StringBuffer buffer, int value) {
  var remaining = value < 0 ? ~(value << 1) : value << 1;
  while (remaining >= 0x20) {
    buffer.writeCharCode((0x20 | (remaining & 0x1f)) + _charOffset);
    remaining >>= 5;
  }
  buffer.writeCharCode(remaining + _charOffset);
}
