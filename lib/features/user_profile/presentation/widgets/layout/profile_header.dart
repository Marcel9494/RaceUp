import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../core/utils/user_initials.dart';
import '../../../../../l10n/app_localizations.dart';

/// Kopf der Profilseite: links der Avatar, rechts daneben der Name und das
/// Datum der Registrierung.
class ProfileHeader extends StatelessWidget {
  static const double _avatarSize = 84.0;

  /// Leer bei Gästen.
  final String name;

  /// `null`, solange das Profil noch lädt.
  final DateTime? registeredAt;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.registeredAt,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final registeredAt = this.registeredAt;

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
              const SizedBox(height: 6.0),
              Text(
                registeredAt == null
                    ? ''
                    : t
                          .translate('user_profile_registered_since')
                          .replaceAll(
                            '{date}',
                            formatDay(registeredAt.toLocal(), t.locale),
                          ),
                style: const TextStyle(
                  fontSize: 14.0,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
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
