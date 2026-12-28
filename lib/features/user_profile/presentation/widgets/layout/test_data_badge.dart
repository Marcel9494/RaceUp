import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Kennzeichnet erfundene Werte, solange es noch keine echten gibt.
class TestDataBadge extends StatelessWidget {
  const TestDataBadge({super.key});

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
