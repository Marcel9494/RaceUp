import 'package:equatable/equatable.dart';

import '../../data/helper_models/geo_position.dart';

/// Strecken der bisher angezeigten Aktivitäten.
///
/// Eine Aktivität, die in keiner der beiden Listen steht, lädt noch.
class ActivityRouteState extends Equatable {
  /// Geladene Strecken nach der ID ihrer Aktivität.
  final Map<String, List<GeoPosition>> routes;

  /// Aktivitäten, deren Strecke nicht geladen werden konnte.
  final Set<String> failedIds;

  const ActivityRouteState({this.routes = const {}, this.failedIds = const {}});

  @override
  List<Object?> get props => [routes, failedIds];
}
