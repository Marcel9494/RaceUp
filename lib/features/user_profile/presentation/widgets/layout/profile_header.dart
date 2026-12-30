import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../core/utils/user_initials.dart';
import '../../../../../core/widgets/test_data_badge.dart';
import '../../../../../data/helper_models/profile/user_profile.dart';
import '../../../../../l10n/app_localizations.dart';

/// Kopf der Profilseite: links der Avatar, rechts daneben der Name, die Werte
/// der aktuellen Saison und das Datum der Registrierung.
class ProfileHeader extends StatelessWidget {
  static const double _avatarSize = 84.0;

  /// Leer bei Gästen.
  final String name;

  /// `null`, solange das Profil noch lädt.
  final UserProfile? profile;

  const ProfileHeader({super.key, required this.name, required this.profile});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final profile = this.profile;

    return Row(
      children: [
        _buildAvatar(),
        const SizedBox(width: 18.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? t.translate('user_guest_name') : name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24.0,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8.0),
              _buildSeason(t),
              const SizedBox(height: 8.0),
              Text(
                profile == null
                    ? ''
                    : t
                          .translate('user_profile_registered_since')
                          .replaceAll(
                            '{date}',
                            formatDay(profile.registeredAt.toLocal(), t.locale),
                          ),
                style: const TextStyle(
                  fontSize: 13.0,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSeason(AppLocalizations t) {
    final season = profile?.currentSeason;

    return Wrap(
      spacing: 18.0,
      runSpacing: 6.0,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _SeasonValue(
          label: t.translate('user_profile_season_distance'),
          value: season == null
              ? '-'
              : t
                    .translate('run_distance')
                    .replaceAll(
                      '{distance}',
                      formatDistance(
                        season.distanceInMeters / 1000.0,
                        t.locale,
                        decimalDigits: 1,
                      ),
                    ),
        ),
        _SeasonValue(
          label: t.translate('user_profile_season_runs'),
          value: season == null ? '-' : '${season.runCount}',
        ),
        if (profile?.hasTestStatistics ?? false) const TestDataBadge(),
      ],
    );
  }

  Widget _buildAvatar() {
    final initials = userInitials(name);

    return Container(
      width: _avatarSize,
      height: _avatarSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surface,
        border: Border.all(color: AppColors.accent, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.25),
            blurRadius: 24.0,
          ),
        ],
      ),
      child: initials.isEmpty
          ? const Icon(
              Icons.person_rounded,
              size: 42.0,
              color: AppColors.accent,
            )
          : ExcludeSemantics(
              child: Text(
                initials,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 30.0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
            ),
    );
  }
}

/// Wert der aktuellen Saison mit seiner Bezeichnung darüber.
class _SeasonValue extends StatelessWidget {
  final String label;
  final String value;

  const _SeasonValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 17.0,
            height: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
