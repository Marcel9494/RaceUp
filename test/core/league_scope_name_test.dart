import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/league/league_scope_name.dart';
import 'package:race_up/data/helper_models/league/league_scope.dart';
import 'package:race_up/l10n/app_localizations.dart';

void main() {
  final t = AppLocalizations(const Locale('de'));

  String nationalName(String? countryCode) =>
      leagueScopeName(t, LeagueScope.national, countryCode: countryCode);

  test('nennt nationale Ligen nach ihrem Land', () {
    expect(nationalName('DE'), 'Deutschland');
    expect(nationalName('AT'), 'Österreich');
    expect(nationalName('CH'), 'Schweiz');
  });

  test('kommt mit einem unbekannten Land zurecht', () {
    expect(nationalName(null), 'Unbekanntes Land');
    expect(nationalName('419'), 'Unbekanntes Land');
  });

  test('nennt internationale Ligen unabhängig vom Land', () {
    expect(
      leagueScopeName(t, LeagueScope.international, countryCode: 'DE'),
      'International',
    );
  });
}
