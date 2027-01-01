import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/helper_models/settings/app_settings.dart';
import '../../data/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

/// Hält die Einstellungen der App, z. B. Sprache und Einheit.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository settingsRepository;

  SettingsBloc({required this.settingsRepository})
    : super(const SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<ChangeLanguage>(
      (event, emit) => _changeSettings(
        emit,
        state.settings.copyWith(languageCode: event.languageCode),
      ),
    );
    on<ChangeDistanceUnit>(
      (event, emit) => _changeSettings(
        emit,
        state.settings.copyWith(distanceUnit: event.distanceUnit),
      ),
    );
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(SettingsLoaded(settings: await settingsRepository.loadSettings()));
    } catch (error, stackTrace) {
      // Die App funktioniert auch mit den Standardwerten.
      addError(error, stackTrace);
      emit(const SettingsLoaded(settings: AppSettings()));
    }
  }

  /// Gilt sofort. Schlägt das Speichern fehl, gilt die Änderung nur bis zum
  /// nächsten Start.
  Future<void> _changeSettings(
    Emitter<SettingsState> emit,
    AppSettings settings,
  ) async {
    emit(SettingsLoaded(settings: settings));
    try {
      await settingsRepository.saveSettings(settings);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
