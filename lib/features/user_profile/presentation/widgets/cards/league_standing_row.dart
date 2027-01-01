import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../data/helper_models/league/league_standing.dart';
import 'league_standing_card.dart';

/// Zeigt die nationale und die internationale Liga nebeneinander.
class LeagueStandingRow extends StatelessWidget {
  final Map<LeagueScope, LeagueStanding> standings;

  /// Land (ISO 3166-1) der nationalen Liga.
  final String? countryCode;

  const LeagueStandingRow({
    super.key,
    required this.standings,
    required this.countryCode,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: cardSpacing,
        children: [
          for (final scope in LeagueScope.values)
            if (standings[scope] case final standing?)
              Expanded(
                child: LeagueStandingCard(
                  scope: scope,
                  countryCode: countryCode,
                  standing: standing,
                ),
              ),
        ],
      ),
    );
  }
}
