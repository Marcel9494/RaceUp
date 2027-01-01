import 'package:equatable/equatable.dart';

import '../../data/helper_models/settings/app_settings.dart';

sealed class SettingsState extends Equatable {
  final AppSettings settings;

  const SettingsState({required this.settings});

  @override
  List<Object?> get props => [settings];
}

/// Bis die Einstellungen geladen sind, gelten die Standardwerte.
final class SettingsInitial extends SettingsState {
  const SettingsInitial() : super(settings: const AppSettings());
}

final class SettingsLoaded extends SettingsState {
  const SettingsLoaded({required super.settings});
}
