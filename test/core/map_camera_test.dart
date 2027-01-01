import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/map/map_camera.dart';
import 'package:race_up/data/helper_models/geo_position.dart';

void main() {
  test('zeigt die ganze Strecke mit Abstand zum Rand', () {
    // 360° / 512 sind bei Zoomstufe 10 genau 512 Pixel.
    final camera = fitRoute(
      const [
        GeoPosition(latitude: 0.0, longitude: 10.0),
        GeoPosition(latitude: 0.0, longitude: 10.703125),
      ],
      size: const Size(612.0, 400.0),
      padding: 50.0,
    );
    expect(camera.zoom, closeTo(10.0, 1e-6));
    expect(camera.center.longitude, closeTo(10.3515625, 1e-6));
    expect(camera.center.latitude, closeTo(0.0, 1e-6));
  });

  test('richtet sich nach der Seite, die weniger Platz hat', () {
    const route = [
      GeoPosition(latitude: 48.0, longitude: 11.0),
      GeoPosition(latitude: 48.1, longitude: 11.01),
    ];
    final flat = fitRoute(route, size: const Size(400.0, 200.0), padding: 20.0);
    final tall = fitRoute(route, size: const Size(400.0, 800.0), padding: 20.0);
    expect(flat.zoom, lessThan(tall.zoom));
    expect(flat.center.latitude, closeTo(48.05, 0.001));
  });

  test('zoomt bei sehr kurzen Strecken nicht zu nah heran', () {
    final camera = fitRoute(
      const [GeoPosition(latitude: 48.0, longitude: 11.0)],
      size: const Size(400.0, 300.0),
      padding: 48.0,
    );
    expect(camera.zoom, 17.0);
    expect(camera.center.latitude, closeTo(48.0, 1e-6));
    expect(camera.center.longitude, closeTo(11.0, 1e-6));
  });
}
