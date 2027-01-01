import 'package:shared_preferences/shared_preferences.dart';

import '../helper_models/settings/app_settings.dart';
import '../helper_models/settings/distance_unit.dart';

/// Lädt und speichert die Einstellungen lokal auf dem Gerät.
///
/// Sie gelten schon vor der Anmeldung und auch für Gäste.
class SettingsRepository {
  static const String languageCodeKey = 'settings_language_code';
  static const String distanceUnitKey = 'settings_distance_unit';

  Future<AppSettings> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final unitName = preferences.getString(distanceUnitKey);
    return AppSettings(
      languageCode: preferences.getString(languageCodeKey),
      distanceUnit:
          DistanceUnit.values.asNameMap()[unitName] ?? DistanceUnit.kilometers,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    final languageCode = settings.languageCode;
    if (languageCode != null) {
      await preferences.setString(languageCodeKey, languageCode);
    }
    await preferences.setString(distanceUnitKey, settings.distanceUnit.name);
  }
}
