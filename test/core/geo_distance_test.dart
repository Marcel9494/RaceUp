import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/map/geo_distance.dart';
import 'package:race_up/data/helper_models/geo_position.dart';

void main() {
  test('berechnet die Luftlinie', () {
    const berlin = GeoPosition(latitude: 52.52, longitude: 13.405);
    const munich = GeoPosition(latitude: 48.1374, longitude: 11.5755);

    expect(calculateDistance(berlin, munich), closeTo(504000.0, 2000.0));
    expect(calculateDistance(berlin, berlin), 0.0);
  });
}
