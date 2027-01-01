import 'package:equatable/equatable.dart';

import '../models/activity.dart';

/// Verweis auf eine Aktivität, um ihre Seite zu öffnen.
class ActivityLink extends Equatable {
  final String id;

  /// Gesetzt, wenn die Aktivität schon geladen ist.
  final Activity? activity;

  const ActivityLink({required this.id}) : activity = null;

  ActivityLink.loaded(Activity this.activity) : id = activity.id;

  @override
  List<Object?> get props => [id, activity];
}
