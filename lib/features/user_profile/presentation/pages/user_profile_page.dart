import 'package:flutter/material.dart';

import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/user_preview.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für das Profil eines Benutzers.
class UserProfilePage extends StatelessWidget {
  final UserPreview user;

  const UserProfilePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('user_profile_title'))),
      body: InfoView(
        icon: Icons.person_rounded,
        title: user.name.isEmpty
            ? t.translate('user_guest_name')
            : user.name,
        description: t.translate('user_profile_coming_soon_description'),
      ),
    );
  }
}
