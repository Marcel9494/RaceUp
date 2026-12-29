import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/recording/activity_recording.dart';
import 'package:race_up/data/helper_models/sport.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/activity.dart';

void main() {
  const route = [
    GeoPosition(latitude: 48.4, longitude: 10.0),
    GeoPosition(latitude: 48.4012, longitude: 10.0005),
  ];
  final startedAt = DateTime.utc(2026, 12, 27, 10, 30);

  test('liest eine gespeicherte Aktivität wieder ein', () {
    final recordingJson = ActivityRecording(
      sport: Sport.run,
      startedAt: startedAt,
      duration: const Duration(seconds: 361),
      distanceInMeters: 1138.6,
      route: route,
      kilometerTimes: const [Duration(milliseconds: 330900)],
    ).toJson();
    final activity = Activity.fromJson({
      ...recordingJson,
      'id': 'activity-1',
      'user': {'id': 'user-1', 'name': 'Lena'},
    });

    expect(
      activity,
      Activity(
        id: 'activity-1',
        user: const UserPreview(id: 'user-1', name: 'Lena'),
        sport: Sport.run,
        startedAt: startedAt.toLocal(),
        duration: const Duration(seconds: 361),
        distanceInMeters: 1139.0,
        route: route,
        kilometerTimes: const [Duration(seconds: 330)],
      ),
    );
  });
}
