import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/widgets/test_data_badge.dart';

/// Abschnitt über den Tabs der Profilseite, mit Überschrift.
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: contentPadding),
            child: Row(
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
                if (isTestData) const TestDataBadge(),
              ],
            ),
          ),
          const SizedBox(height: 12.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: cardSpacing),
            child: child,
          ),
        ],
      ),
    );
  }
}
