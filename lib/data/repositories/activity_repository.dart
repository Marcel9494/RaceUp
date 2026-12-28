import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../helper_models/geo_position.dart';
import '../helper_models/recording/activity_recording.dart';
import '../helper_models/sport.dart';
import '../helper_models/user_preview.dart';
import '../models/activity.dart';

/// Lädt und speichert die Aktivitäten.
class ActivityRepository {
  static const String _table = 'activities';
  static const String _columns =
      'id, sport, started_at, duration_seconds, distance_meters, route, '
      'user:users(id, name)';

  /// Begrenzt die Datenmenge, da jede Aktivität ihre Strecke enthält.
  static const int _maxActivityCount = 100;
  static const Duration _saveTimeout = Duration(seconds: 15);

  SupabaseClient get _client => Supabase.instance.client;

  /// Lädt die neuesten Aktivitäten für die Weltkarte.
  ///
  /// Sportarten, die diese App-Version noch nicht kennt, werden ausgelassen.
  /// Solange es noch keine Aktivität gibt, erscheint ein Testlauf in der Nähe
  /// von [center].
  Future<List<Activity>> loadActivities({required GeoPosition center}) async {
    final rows = await _client
        .from(_table)
        .select(_columns)
        .inFilter('sport', [for (final sport in Sport.values) sport.name])
        .order('started_at', ascending: false)
        .limit(_maxActivityCount);
    if (rows.isEmpty) {
      return [_createTestRun(center)];
    }
    return [for (final row in rows) Activity.fromJson(row)];
  }

  /// Speichert eine beendete Aktivität für den angemeldeten Benutzer.
  ///
  /// Kann nach einem Fehler wiederholt werden, ohne dass die Aktivität
  /// doppelt gespeichert wird.
  Future<void> saveActivity(ActivityRecording recording) async {
    await _client
        .from(_table)
        .upsert(
          recording.toJson(),
          onConflict: 'user_id,started_at',
          ignoreDuplicates: true,
        )
        .timeout(_saveTimeout);
  }

  Activity _createTestRun(GeoPosition center) {
    return Activity(
      id: 'test-run',
      user: const UserPreview(id: 'test-user', name: 'Testbenutzer'),
      sport: Sport.run,
      startedAt: DateTime(2026, 12, 27, 10, 30),
      duration: const Duration(minutes: 26, seconds: 24),
      distanceInMeters: 4800.0,
      route: _createTestRoute(center),
    );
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
