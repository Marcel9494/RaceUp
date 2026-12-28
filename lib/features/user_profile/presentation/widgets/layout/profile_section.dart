import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Abschnitt der Profilseite mit Überschrift und einer Fläche für den Inhalt.
class ProfileSection extends StatelessWidget {
  final String title;

  /// Kennzeichnet erfundene Werte, solange es noch keine echten gibt.
  final bool isTestData;
  final Widget child;

  const ProfileSection({
    super.key,
    required this.title,
    this.isTestData = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isTestData) const _TestDataBadge(),
            ],
          ),
          const SizedBox(height: 12.0),
          child,
        ],
      ),
    );
  }
}

class _TestDataBadge extends StatelessWidget {
  const _TestDataBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        AppLocalizations.of(context).translate('user_profile_test_data'),
        style: const TextStyle(fontSize: 11.0, color: AppColors.mutedText),
      ),
    );
  }
}
