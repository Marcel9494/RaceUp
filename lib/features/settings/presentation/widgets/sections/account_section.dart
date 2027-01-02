import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../blocs/account/account_bloc.dart';
import '../../../../../blocs/account/account_state.dart';
import '../../../../../blocs/settings/settings_bloc.dart';
import '../../../../../blocs/settings/settings_event.dart';
import '../../../../../blocs/settings/settings_state.dart';
import '../../../../../blocs/user/user_bloc.dart';
import '../../../../../blocs/user/user_event.dart';
import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/utils/user/locale_code.dart';
import '../../../../../data/helper_models/settings/distance_unit.dart';
import '../../../../../l10n/app_localizations.dart';
import '../bottom_sheets/show_selection_bottom_sheet.dart';
import '../cards/settings_section_card.dart';
import '../cards/settings_tile.dart';
import '../deco/distance_unit_symbol.dart';

/// Sprache, Einheit und die Angaben zum Konto.
class AccountSection extends StatelessWidget {
  /// Größe der Flaggen und Einheiten in der Auswahl.
  static const Size _optionSize = Size(46.0, 32.0);

  const AccountSection({super.key});

  Future<void> _selectLanguage(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final languageCode = await showSelectionBottomSheet(
      context,
      title: t.translate('settings_change_language'),
      options: [
        for (final locale in AppLocalizations.supportedLocales)
          (
            value: locale.languageCode,
            title: t.translate('settings_language_${locale.languageCode}'),
            leading: CountryFlag.fromCountryCode(
              locale.countryCode!,
              theme: ImageTheme(
                width: _optionSize.width,
                height: _optionSize.height,
                shape: const RoundedRectangle(6.0),
              ),
            ),
          ),
      ],
      selected: t.locale.languageCode,
    );
    if (languageCode == null || !context.mounted) {
      return;
    }
    context.read<SettingsBloc>().add(
      ChangeLanguage(languageCode: languageCode),
    );
    context.read<UserBloc>().add(
      UpdateUserLanguage(
        languageCode: languageCode,
        deviceCountryCode: deviceCountryCode(),
      ),
    );
  }

  Future<void> _selectDistanceUnit(
    BuildContext context,
    DistanceUnit currentUnit,
  ) async {
    final t = AppLocalizations.of(context);
    final unit = await showSelectionBottomSheet(
      context,
      title: t.translate('settings_change_distance_unit'),
      options: [
        for (final unit in DistanceUnit.values)
          (
            value: unit,
            title: t.translate(unit.nameKey),
            leading: DistanceUnitSymbol(unit: unit, size: _optionSize),
          ),
      ],
      selected: currentUnit,
    );
    if (unit != null && context.mounted) {
      context.read<SettingsBloc>().add(ChangeDistanceUnit(distanceUnit: unit));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        final distanceUnit = settingsState.settings.distanceUnit;

        return BlocBuilder<AccountBloc, AccountState>(
          builder: (context, accountState) => SettingsSectionCard(
            title: t.translate('settings_account_section'),
            tiles: [
              SettingsTile(
                leading: CountryFlag.fromCountryCode(
                  t.locale.countryCode!,
                  theme: const ImageTheme(
                    width: SettingsTile.iconSize,
                    height: SettingsTile.iconSize,
                    shape: Circle(),
                  ),
                ),
                title: t.translate('settings_language'),
                value: t.translate(
                  'settings_language_${t.locale.languageCode}',
                ),
                onTap: () => _selectLanguage(context),
              ),
              SettingsTile(
                icon: Icons.straighten_rounded,
                title: t.translate('settings_distance_unit'),
                value: t.translate(distanceUnit.nameKey),
                onTap: () => _selectDistanceUnit(context, distanceUnit),
              ),
              SettingsTile.comingSoon(
                icon: Icons.watch_rounded,
                title: t.translate('settings_connect'),
              ),
              // Gäste haben keine E-Mail-Adresse und bei einer Anmeldung mit
              // Google gehört sie zum Google-Konto.
              if (accountState.account?.hasEmailLogin ?? false)
                SettingsTile(
                  icon: Icons.email_rounded,
                  title: t.translate('settings_change_email'),
                  onTap: () =>
                      Navigator.of(context).pushNamed(changeEmailRoute),
                ),
              SettingsTile.comingSoon(
                icon: Icons.badge_rounded,
                title: t.translate('settings_change_name'),
              ),
              SettingsTile.comingSoon(
                icon: Icons.lock_reset_rounded,
                title: t.translate('settings_change_password'),
              ),
              SettingsTile.comingSoon(
                icon: Icons.location_off_rounded,
                title: t.translate('settings_protect_location'),
              ),
            ],
          ),
        );
      },
    );
  }
}
