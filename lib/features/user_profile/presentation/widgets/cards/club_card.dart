import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../data/helper_models/profile/club_membership.dart';
import '../../../../../l10n/app_localizations.dart';

/// Zeigt den Club eines Benutzers mit den aktuellen Ligen des Clubs. Öffnet
/// beim Antippen die Seite des Clubs.
class ClubCard extends StatelessWidget {
  /// `null`, wenn der Benutzer in keinem Club ist.
  final ClubMembership? membership;

  const ClubCard({super.key, required this.membership});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final membership = this.membership;

    return SurfaceCard(
      onTap: membership == null
          ? null
          : () => Navigator.of(
              context,
            ).pushNamed(clubRoute, arguments: membership.club),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24.0,
            backgroundColor: AppColors.accent.withValues(alpha: 0.14),
            foregroundColor: AppColors.accent,
            child: const Icon(Icons.groups_rounded, size: 26.0),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  membership?.club.name ?? t.translate('user_profile_no_club'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (membership != null) ...[
                  const SizedBox(height: 6.0),
                  Wrap(
                    spacing: 16.0,
                    runSpacing: 4.0,
                    children: [
                      for (final scope in LeagueScope.values)
                        if (membership.leagueLevels[scope] case final level?)
                          _ClubLeague(scope: scope, level: level),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (membership != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
        ],
      ),
    );
  }
}

class _ClubLeague extends StatelessWidget {
  final LeagueScope scope;
  final int level;

  const _ClubLeague({required this.scope, required this.level});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${t.translate('league_scope_${scope.name}')} ',
            style: const TextStyle(color: AppColors.mutedText),
          ),
          TextSpan(
            text: t.translate('league_level').replaceAll('{level}', '$level'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      style: const TextStyle(fontSize: 14.0),
    );
  }
}
