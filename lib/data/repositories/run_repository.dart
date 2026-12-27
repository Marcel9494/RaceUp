import 'dart:math' as math;

import '../helper_models/geo_position.dart';
import '../helper_models/user_preview.dart';
import '../models/run.dart';

/// Lädt die Läufe für die Weltkarte.
///
/// Liefert vorerst nur einen Testlauf. Später kommen die Läufe aus Supabase.
class RunRepository {
  Future<List<Run>> loadRuns({required GeoPosition center}) async {
    return [
      Run(
        id: 'test-run',
        name: 'Testlauf',
        user: const UserPreview(id: 'test-user', name: 'Testbenutzer'),
        startedAt: DateTime(2026, 12, 27, 10, 30),
        duration: const Duration(minutes: 26, seconds: 24),
        distanceInMeters: 4800.0,
        route: _createTestRoute(center),
      ),
    ];
  }

  /// Erzeugt einen Rundlauf von 4,8 km, der kurz neben [center] beginnt.
  ///
  /// Die Strecke ist frei erfunden und folgt keinen echten Wegen.
  List<GeoPosition> _createTestRoute(GeoPosition center) {
    const pointCount = 120;
    const radius = 720.0;
    const startOffset = 60.0;
    const metersPerDegree = 111320.0;
    final metersPerLongitudeDegree =
        metersPerDegree * math.cos(center.latitude * math.pi / 180.0);

    double distanceFromMiddle(double angle) =>
        radius *
        (1.0 + 0.18 * math.sin(2.0 * angle) + 0.12 * math.cos(3.0 * angle));

    return [
      for (var index = 0; index <= pointCount; index++)
        () {
          final angle = 2.0 * math.pi * index / pointCount;
          final distance = distanceFromMiddle(angle);
          final east =
              distance * math.cos(angle) -
              distanceFromMiddle(0.0) +
              startOffset;
          final north = distance * math.sin(angle);
          return GeoPosition(
            latitude: center.latitude + north / metersPerDegree,
            longitude: center.longitude + east / metersPerLongitudeDegree,
          );
        }(),
    ];
  }
}
