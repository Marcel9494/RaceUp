import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/consts/test_data_consts.dart';
import '../../core/utils/league/season_calculator.dart';
import '../../core/utils/map/route_codec.dart';
import '../helper_models/geo_position.dart';
import '../helper_models/profile/activity_history.dart';
import '../helper_models/profile/activity_summary.dart';
import '../helper_models/recording/activity_recording.dart';
import '../helper_models/sport.dart';
import '../helper_models/user_preview.dart';
import '../models/activity.dart';

/// Lädt und speichert die Aktivitäten.
class ActivityRepository {
  static const String _table = 'activities';
  static const String _columns =
      'id, sport, started_at, duration_seconds, distance_meters, route, '
      'kilometer_times, user:users(id, name)';

  /// Begrenzt die Datenmenge, da jede Aktivität ihre Strecke enthält.
  static const int _maxActivityCount = 100;
  static const Duration _saveTimeout = Duration(seconds: 15);

  static const String _summaryColumns =
      'id, started_at, duration_seconds, distance_meters';

  /// So viele Zeilen gibt Supabase höchstens auf einmal zurück.
  static const int _pageSize = 1000;

  static const String _testIdPrefix = 'test-run';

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

  /// Lädt eine einzelne Aktivität mit ihrer Strecke.
  Future<Activity> loadActivity(String activityId) async {
    if (activityId.startsWith(_testIdPrefix)) {
      return _createTestActivity(activityId);
    }
    final json = await _client
        .from(_table)
        .select(_columns)
        .eq('id', activityId)
        .single();
    return Activity.fromJson(json);
  }

  /// Lädt nur die Strecke einer Aktivität.
  Future<List<GeoPosition>> loadRoute(String activityId) async {
    if (activityId.startsWith(_testIdPrefix)) {
      return _createTestActivity(activityId).route;
    }
    final json = await _client
        .from(_table)
        .select('route')
        .eq('id', activityId)
        .single();
    return decodeRoute(json['route'] as String);
  }

  /// Lädt die Werte aller Läufe eines Benutzers für seine Statistik.
  ///
  /// Solange er noch keinen Lauf hat, kommen Testdaten zurück.
  Future<ActivityHistory> loadActivityHistory(String userId) async {
    final activities = userId == testUserId
        ? const <ActivitySummary>[]
        : await _loadActivitySummaries(userId);
    return activities.isEmpty
        ? ActivityHistory(activities: _createTestSummaries(), isTestData: true)
        : ActivityHistory(activities: activities);
  }

  Future<List<ActivitySummary>> _loadActivitySummaries(String userId) async {
    final summaries = <ActivitySummary>[];
    while (true) {
      final rows = await _client
          .from(_table)
          .select(_summaryColumns)
          .eq('user_id', userId)
          .eq('sport', Sport.run.name)
          .order('started_at', ascending: true)
          .range(summaries.length, summaries.length + _pageSize - 1);
      summaries.addAll(rows.map(ActivitySummary.fromJson));
      if (rows.length < _pageSize) {
        return summaries;
      }
    }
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
    const duration = Duration(minutes: 26, seconds: 24);
    const distanceInMeters = 4800.0;
    return Activity(
      id: _testIdPrefix,
      user: const UserPreview(id: testUserId, name: testUserName),
      sport: Sport.run,
      startedAt: DateTime(2026, 12, 27, 10, 30),
      duration: duration,
      distanceInMeters: distanceInMeters,
      route: _createTestRoute(center, distanceInMeters: distanceInMeters),
      kilometerTimes: _createTestKilometerTimes(duration, distanceInMeters),
    );
  }

  /// Ergänzt einen Testlauf aus dem Profil um eine Strecke.
  Activity _createTestActivity(String activityId) {
    final summary = _createTestSummaries().firstWhere(
      (summary) => summary.id == activityId,
    );
    return Activity(
      id: summary.id,
      user: const UserPreview(id: testUserId, name: testUserName),
      sport: Sport.run,
      startedAt: summary.startedAt.toLocal(),
      duration: summary.duration,
      distanceInMeters: summary.distanceInMeters,
      route: _createTestRoute(
        testPosition,
        distanceInMeters: summary.distanceInMeters,
      ),
      kilometerTimes: _createTestKilometerTimes(
        summary.duration,
        summary.distanceInMeters,
      ),
    );
  }

  /// Erzeugt Läufe für die letzten zehn Saisons.
  List<ActivitySummary> _createTestSummaries() {
    const seasonCount = 10;
    const marathonSeason = 2;
    const marathonDistance = 42.3;
    // Distanzen in Kilometern, aus denen sich jede Saison bedient.
    const distances = [
      5.2, 10.4, 7.8, 6.1, 21.3, 8.5, 12.6, //
      5.0, 10.1, 15.4, 11.8, 6.7, 9.2,
    ];
    final now = DateTime.now();
    final currentSeason = seasonStartOf(now);

    return [
      for (var seasonsAgo = seasonCount - 1; seasonsAgo >= 0; seasonsAgo--)
        for (var run = 0; run < 5 + seasonsAgo * 3 % 5; run++)
          () {
            final distance = seasonsAgo == marathonSeason && run == 0
                ? marathonDistance
                : distances[(seasonsAgo * 5 + run) % distances.length];
            final secondsPerKilometer = 330 + (seasonsAgo * 7 + run * 11) % 40;
            return ActivitySummary(
              id: '$_testIdPrefix-$seasonsAgo-$run',
              startedAt: DateTime.utc(
                currentSeason.year,
                currentSeason.month - seasonsAgo,
                1 + run * 3,
                7,
              ),
              duration: Duration(
                seconds: (distance * secondsPerKilometer).round(),
              ),
              distanceInMeters: distance * 1000.0,
            );
          }(),
    ].where((activity) => activity.startedAt.isBefore(now)).toList();
  }

  /// Erzeugt Zwischenzeiten, die leicht um ein gleichmäßiges Tempo schwanken.
  List<Duration> _createTestKilometerTimes(
    Duration duration,
    double distanceInMeters,
  ) {
    // Abweichung in Sekunden nach jedem Kilometer.
    const deviations = [6, 2, 5, -2, 0, -3, 2, 0];
    final secondsPerKilometer = duration.inSeconds * 1000.0 / distanceInMeters;
    return [
      for (
        var kilometer = 1;
        kilometer <= distanceInMeters ~/ 1000.0;
        kilometer++
      )
        Duration(
          seconds:
              (kilometer * secondsPerKilometer).round() +
              deviations[(kilometer - 1) % deviations.length],
        ),
    ];
  }

  /// Erzeugt einen Rundlauf, der kurz neben [center] beginnt.
  ///
  /// Die Strecke ist frei erfunden und folgt keinen echten Wegen.
  List<GeoPosition> _createTestRoute(
    GeoPosition center, {
    required double distanceInMeters,
  }) {
    const pointCount = 120;
    // Mit diesem Radius ist die Runde so lang wie gewünscht.
    final radius = 0.15 * distanceInMeters;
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
