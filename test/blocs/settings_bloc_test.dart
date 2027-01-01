import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/settings/settings_bloc.dart';
import 'package:race_up/blocs/settings/settings_event.dart';
import 'package:race_up/blocs/settings/settings_state.dart';
import 'package:race_up/data/helper_models/settings/app_settings.dart';
import 'package:race_up/data/helper_models/settings/distance_unit.dart';
import 'package:race_up/data/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  SettingsBloc createBloc() {
    final bloc = SettingsBloc(settingsRepository: SettingsRepository());
    addTearDown(bloc.close);
    return bloc;
  }

  /// Startet die App mit den zuletzt gespeicherten Einstellungen.
  Future<AppSettings> loadSettings() async {
    final bloc = createBloc()..add(const LoadSettings());
    final state = await bloc.stream.first;
    return state.settings;
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('beginnt mit der Sprache des Geräts und Kilometern', () async {
    final settings = await loadSettings();
    expect(settings.languageCode, isNull);
    expect(settings.distanceUnit, DistanceUnit.kilometers);
  });

  test('übernimmt eine Änderung sofort und merkt sie sich', () async {
    const settings = AppSettings(
      languageCode: 'en',
      distanceUnit: DistanceUnit.miles,
    );
    final bloc = createBloc();
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder(const [
        SettingsLoaded(settings: AppSettings(languageCode: 'en')),
        SettingsLoaded(settings: settings),
      ]),
    );
    bloc
      ..add(const ChangeLanguage(languageCode: 'en'))
      ..add(const ChangeDistanceUnit(distanceUnit: DistanceUnit.miles));
    await expectation;
    await pumpEventQueue();

    expect(await loadSettings(), settings);
  });

  test('ignoriert eine unbekannte Einheit', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.distanceUnitKey: 'yards',
    });
    final settings = await loadSettings();
    expect(settings.distanceUnit, DistanceUnit.kilometers);
  });
}
