import 'package:flutter/material.dart';

import '../../data/helper_models/user_preview.dart';
import '../../l10n/app_localizations.dart';
import '../consts/route_consts.dart';
import '../styles/app_colors.dart';

/// Zeigt einen Benutzer und öffnet beim Antippen sein Profil.
class UserTile extends StatelessWidget {
  final UserPreview user;

  const UserTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      horizontalTitleGap: 12.0,
      leading: CircleAvatar(
        radius: 16.0,
        backgroundColor: AppColors.accent.withValues(alpha: 0.14),
        foregroundColor: AppColors.accent,
        child: const Icon(Icons.person_rounded, size: 20.0),
      ),
      title: Text(
        user.name.isEmpty
            ? AppLocalizations.of(context).translate('user_guest_name')
            : user.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.mutedText,
      ),
      onTap: () => Navigator.of(
        context,
      ).pushNamed(userProfileRoute, arguments: user),
    );
  }
}
