import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'text_badge.dart';

/// Kennzeichnet erfundene Werte, solange es noch keine echten gibt.
class TestDataBadge extends StatelessWidget {
  const TestDataBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return TextBadge(
      text: AppLocalizations.of(context).translate('app_test_data'),
    );
  }
}
