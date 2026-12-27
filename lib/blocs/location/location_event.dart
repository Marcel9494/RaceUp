import 'package:equatable/equatable.dart';

sealed class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

/// Die Karte wurde geöffnet und möchte den eigenen Standort anzeigen.
final class LocationAccessRequested extends LocationEvent {
  const LocationAccessRequested();
}

/// Der Benutzer möchte zu seinem aktuellen Standort springen.
final class CurrentPositionRequested extends LocationEvent {
  const CurrentPositionRequested();
}
