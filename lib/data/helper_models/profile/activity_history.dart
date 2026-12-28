import 'package:equatable/equatable.dart';

import 'activity_summary.dart';

/// Alle bisherigen Läufe eines Benutzers, die ältesten zuerst.
class ActivityHistory extends Equatable {
  final List<ActivitySummary> activities;
  final bool isTestData;

  const ActivityHistory({required this.activities, this.isTestData = false});

  @override
  List<Object?> get props => [activities, isTestData];
}
