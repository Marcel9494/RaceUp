import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/season_formatter.dart';
import '../../../../../core/utils/user_initials.dart';
import '../../../../../l10n/app_localizations.dart';

/// Kopf der Profilseite mit Avatar, Name und Datum der Registrierung.
class ProfileHeader extends StatelessWidget {
  static const double _avatarSize = 96.0;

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

    return Column(
      children: [
        _buildAvatar(),
        const SizedBox(height: 16.0),
        Text(
          name.isEmpty ? t.translate('user_guest_name') : name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 26.0,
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
                      formatMonth(registeredAt.toLocal(), t.locale),
                    ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15.0, color: AppColors.mutedText),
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
          ? const Icon(Icons.person_rounded, size: 48.0, color: AppColors.accent)
          : ExcludeSemantics(
              child: Text(
                initials,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 34.0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
            ),
    );
  }
}
