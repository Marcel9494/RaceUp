import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/widgets/test_data_badge.dart';

/// Scrollbarer Inhalt eines Tabs der Profilseite.
///
/// Die Einträge entstehen erst, wenn sie sichtbar werden.
class ProfileTabList extends StatelessWidget {
  final bool isTestData;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  const ProfileTabList({
    super.key,
    required this.isTestData,
    required this.itemCount,
    required this.itemBuilder,
  });

  /// Für Tabs mit nur einem Inhalt.
  ProfileTabList.single({
    super.key,
    required this.isTestData,
    required Widget child,
  }) : itemCount = 1,
       itemBuilder = ((context, index) => child);

  @override
  Widget build(BuildContext context) {
    final badgeCount = isTestData ? 1 : 0;

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        cardSpacing,
        16.0,
        cardSpacing,
        32.0 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: itemCount + badgeCount,
      separatorBuilder: (context, index) => const SizedBox(height: cardSpacing),
      itemBuilder: (context, index) => index < badgeCount
          ? const Padding(
              padding: EdgeInsets.only(right: contentPadding - cardSpacing),
              child: Align(
                alignment: Alignment.centerRight,
                child: TestDataBadge(),
              ),
            )
          : itemBuilder(context, index - badgeCount),
    );
  }
}
