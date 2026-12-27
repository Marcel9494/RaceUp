import 'package:equatable/equatable.dart';

import '../../data/helper_models/geo_position.dart';

sealed class LocationState extends Equatable {
  /// Ob die App auf den Standort zugreifen und ihn anzeigen darf.
  final bool hasAccess;

  const LocationState({required this.hasAccess});

  @override
  List<Object?> get props => [hasAccess];
}

final class LocationInitial extends LocationState {
  const LocationInitial({super.hasAccess = false});
}

/// Die aktuelle Position wird ermittelt.
final class LocationLoading extends LocationState {
  const LocationLoading({required super.hasAccess});
}

final class LocationLoaded extends LocationState {
  final GeoPosition position;

  const LocationLoaded({required this.position}) : super(hasAccess: true);

  @override
  List<Object?> get props => [hasAccess, position];
}

final class LocationFailure extends LocationState {
  /// Übersetzungsschlüssel der Fehlermeldung.
  final String messageKey;

  const LocationFailure({required super.hasAccess, required this.messageKey});

  @override
  List<Object?> get props => [hasAccess, messageKey];
}
