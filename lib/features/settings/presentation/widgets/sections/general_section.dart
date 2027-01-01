import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../data/helper_models/feedback_type.dart';
import '../../../../../l10n/app_localizations.dart';
import '../cards/settings_section_card.dart';
import '../cards/settings_tile.dart';

/// Informationen zur App, Kontakt zu den Entwicklern und das Abonnement.
class GeneralSection extends StatelessWidget {
  const GeneralSection({super.key});

  void _openFeedback(BuildContext context, FeedbackType type) {
    Navigator.of(context).pushNamed(feedbackRoute, arguments: type);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SettingsSectionCard(
      title: t.translate('settings_general_section'),
      tiles: [
        SettingsTile(
          icon: Icons.info_outline_rounded,
          title: t.translate('settings_about'),
          onTap: () => Navigator.of(context).pushNamed(aboutRoute),
        ),
        // Folgt, sobald es die Homepage gibt.
        SettingsTile.comingSoon(
          icon: Icons.language_rounded,
          title: t.translate('settings_homepage'),
        ),
        SettingsTile(
          icon: Icons.feedback_rounded,
          title: t.translate('settings_feedback'),
          onTap: () => _openFeedback(context, FeedbackType.feedback),
        ),
        SettingsTile(
          icon: Icons.bug_report_rounded,
          title: t.translate('settings_bug_report'),
          onTap: () => _openFeedback(context, FeedbackType.bugReport),
        ),
        // Folgt mit der Anbindung an RevenueCat.
        SettingsTile.comingSoon(
          icon: Icons.workspace_premium_rounded,
          title: t.translate('settings_subscription'),
        ),
      ],
    );
  }
}
