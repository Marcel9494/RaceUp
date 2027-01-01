import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../cards/settings_section_card.dart';
import '../cards/settings_tile.dart';

/// Rechtliche Angaben. Die Inhalte folgen vor der Veröffentlichung der App.
class LegalSection extends StatelessWidget {
  const LegalSection({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SettingsSectionCard(
      title: t.translate('settings_legal_section'),
      tiles: [
        SettingsTile.comingSoon(
          icon: Icons.description_rounded,
          title: t.translate('settings_imprint'),
        ),
        SettingsTile.comingSoon(
          icon: Icons.security_rounded,
          title: t.translate('settings_privacy_policy'),
        ),
        SettingsTile.comingSoon(
          icon: Icons.receipt_long_rounded,
          title: t.translate('settings_terms_of_use'),
        ),
        SettingsTile.comingSoon(
          icon: Icons.assignment_return_rounded,
          title: t.translate('settings_right_of_withdrawal'),
        ),
        SettingsTile.comingSoon(
          icon: Icons.copyright_rounded,
          title: t.translate('settings_licenses'),
        ),
      ],
    );
  }
}
