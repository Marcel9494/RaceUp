import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/map/route_codec.dart';
import 'package:race_up/data/helper_models/geo_position.dart';

void main() {
  // Beispiel aus der Dokumentation von Google.
  const route = [
    GeoPosition(latitude: 38.5, longitude: -120.2),
    GeoPosition(latitude: 40.7, longitude: -120.95),
    GeoPosition(latitude: 43.252, longitude: -126.453),
  ];
  const encodedRoute = r'_p~iF~ps|U_ulLnnqC_mqNvxq`@';

  test('wandelt eine Strecke in Text um', () {
    expect(encodeRoute(route), encodedRoute);
    expect(encodeRoute(const []), isEmpty);
  });

  test('liest eine Strecke aus Text', () {
    expect(decodeRoute(encodedRoute), route);
    expect(decodeRoute(''), isEmpty);
  });
}
