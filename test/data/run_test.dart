import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/run_recording.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/run.dart';

void main() {
  const route = [
    GeoPosition(latitude: 48.4, longitude: 10.0),
    GeoPosition(latitude: 48.4012, longitude: 10.0005),
  ];
  final startedAt = DateTime.utc(2026, 12, 27, 10, 30);

  test('liest einen gespeicherten Lauf wieder ein', () {
    final recordingJson = RunRecording(
      startedAt: startedAt,
      duration: const Duration(seconds: 61),
      distanceInMeters: 138.6,
      route: route,
    ).toJson();
    final run = Run.fromJson({
      ...recordingJson,
      'id': 'run-1',
      'user': {'id': 'user-1', 'name': 'Lena'},
    });

    expect(
      run,
      Run(
        id: 'run-1',
        user: const UserPreview(id: 'user-1', name: 'Lena'),
        startedAt: startedAt.toLocal(),
        duration: const Duration(seconds: 61),
        distanceInMeters: 139.0,
        route: route,
      ),
    );
  });
}
