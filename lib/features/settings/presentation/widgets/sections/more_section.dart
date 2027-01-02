import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../blocs/account/account_bloc.dart';
import '../../../../../blocs/account/account_event.dart';
import '../../../../../blocs/auth/auth_bloc.dart';
import '../../../../../blocs/auth/auth_event.dart';
import '../../../../../core/widgets/sign_out_dialog.dart';
import '../../../../../l10n/app_localizations.dart';
import '../cards/settings_section_card.dart';
import '../cards/settings_tile.dart';
import '../dialogs/delete_account_dialog.dart';

/// Abmelden und Konto löschen.
class MoreSection extends StatelessWidget {
  /// Ob das Abmelden gerade läuft.
  final bool isSigningOut;

  /// Ob das Konto gerade gelöscht wird.
  final bool isDeletingAccount;

  const MoreSection({
    super.key,
    required this.isSigningOut,
    required this.isDeletingAccount,
  });

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showSignOutDialog(
      context,
      isGuest: context.read<AccountBloc>().state.account?.isGuest ?? false,
    );
    if (isConfirmed && context.mounted) {
      context.read<AuthBloc>().add(const AuthSignOutRequested());
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteAccountDialog(),
    );
    if (isConfirmed == true && context.mounted) {
      context.read<AccountBloc>().add(const DeleteAccount());
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SettingsSectionCard(
      title: t.translate('settings_more_section'),
      tiles: [
        SettingsTile(
          icon: Icons.logout_rounded,
          title: t.translate('auth_sign_out'),
          isLoading: isSigningOut,
          onTap: () => _signOut(context),
        ),
        SettingsTile(
          icon: Icons.delete_forever_rounded,
          title: t.translate('settings_delete_account'),
          isDestructive: true,
          isLoading: isDeletingAccount,
          onTap: () => _deleteAccount(context),
        ),
      ],
    );
  }
}
