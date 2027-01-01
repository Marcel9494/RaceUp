import '../../../data/helper_models/league/league_scope.dart';
import '../../../l10n/app_localizations.dart';

/// Bezeichnung für die Reichweite einer Liga.
///
/// Nationale Ligen heißen wie ihr Land, z. B. Deutschland. [countryCode] ist
/// der Code nach ISO 3166-1, z. B. `DE`.
String leagueScopeName(
  AppLocalizations t,
  LeagueScope scope, {
  required String? countryCode,
}) {
  if (scope == LeagueScope.international) {
    return t.translate('league_scope_international');
  }
  final key = 'country_${countryCode?.toLowerCase()}';
  final name = t.translate(key);
  // Ohne Übersetzung kommt der Schlüssel selbst zurück.
  return name == key ? t.translate('country_unknown') : name;
}
