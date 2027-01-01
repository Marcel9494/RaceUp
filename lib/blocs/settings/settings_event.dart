import 'package:equatable/equatable.dart';

import '../../data/helper_models/settings/distance_unit.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt die auf dem Gerät gespeicherten Einstellungen.
final class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

/// Zeigt die App in einer anderen Sprache (ISO 639) an, z. B. `en`.
final class ChangeLanguage extends SettingsEvent {
  final String languageCode;

  const ChangeLanguage({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

/// Zeigt alle Strecken in einer anderen Einheit an.
final class ChangeDistanceUnit extends SettingsEvent {
  final DistanceUnit distanceUnit;

  const ChangeDistanceUnit({required this.distanceUnit});

  @override
  List<Object?> get props => [distanceUnit];
}
