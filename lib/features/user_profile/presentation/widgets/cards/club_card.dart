import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/club_preview.dart';
import '../../../../../l10n/app_localizations.dart';

/// Zeigt den Club eines Benutzers. Öffnet beim Antippen die Seite des Clubs.
class ClubCard extends StatelessWidget {
  /// `null`, wenn der Benutzer in keinem Club ist.
  final ClubPreview? club;

  const ClubCard({super.key, required this.club});

  @override
  Widget build(BuildContext context) {
    final club = this.club;

    return SurfaceCard(
      onTap: club == null
          ? null
          : () => Navigator.of(context).pushNamed(clubRoute, arguments: club),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18.0,
            backgroundColor: AppColors.accent.withValues(alpha: 0.14),
            foregroundColor: AppColors.accent,
            child: const Icon(Icons.groups_rounded, size: 20.0),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Text(
              club?.name ??
                  AppLocalizations.of(
                    context,
                  ).translate('user_profile_no_club'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (club != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
        ],
      ),
    );
  }
}
