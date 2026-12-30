import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/profile/activity_history.dart';
import 'package:race_up/data/helper_models/recording/activity_recording.dart';
import 'package:race_up/data/models/activity.dart';
import 'package:race_up/data/repositories/activity_repository.dart';

/// Hält die Aktivitäten im Speicher statt in Supabase.
class FakeActivityRepository implements ActivityRepository {
  List<Activity> activities = [];
  final List<ActivityRecording> savedRecordings = [];
  ActivityHistory activityHistory = const ActivityHistory(activities: []);
  bool isFailing = false;

  @override
  Future<List<Activity>> loadActivities({required GeoPosition center}) async {
    _throwIfFailing();
    return activities;
  }

  @override
  Future<Activity> loadActivity(String activityId) async {
    _throwIfFailing();
    return activities.firstWhere((activity) => activity.id == activityId);
  }

  @override
  Future<List<GeoPosition>> loadRoute(String activityId) async =>
      (await loadActivity(activityId)).route;

  @override
  Future<ActivityHistory> loadActivityHistory(String userId) async {
    _throwIfFailing();
    return activityHistory;
  }

  @override
  Future<void> saveActivity(ActivityRecording recording) async {
    _throwIfFailing();
    savedRecordings.add(recording);
  }

  void _throwIfFailing() {
    if (isFailing) {
      throw Exception('Keine Verbindung');
    }
  }
}
