import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/account/account_bloc.dart';
import '../../../../blocs/account/account_state.dart';
import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../core/consts/layout_consts.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/sections/account_section.dart';
import '../widgets/sections/general_section.dart';
import '../widgets/sections/legal_section.dart';
import '../widgets/sections/more_section.dart';

/// Einstellungen der App.
///
/// Nach dem Abmelden und dem Löschen des Kontos schließt die
/// AuthenticationGatePage diese Seite.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _showError(BuildContext context, String messageKey) {
    showAppSnackBar(
      context,
      message: AppLocalizations.of(context).translate(messageKey),
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is AuthFailure) {
      _showError(context, state.messageKey);
    }
  }

  void _onAccountStateChanged(BuildContext context, AccountState state) {
    // Fehler beim Ändern der E-Mail-Adresse meldet deren Seite.
    if (state is AccountFailure && state.action == AccountAction.deletion) {
      _showError(context, state.messageKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).translate('settings_title')),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: _onAuthStateChanged,
        builder: (context, authState) =>
            BlocConsumer<AccountBloc, AccountState>(
              listener: _onAccountStateChanged,
              builder: (context, accountState) => _buildSections(
                isSigningOut: authState is AuthLoading,
                isDeletingAccount:
                    accountState is AccountLoading &&
                    accountState.action == AccountAction.deletion,
              ),
            ),
      ),
    );
  }

  Widget _buildSections({
    required bool isSigningOut,
    required bool isDeletingAccount,
  }) {
    return AbsorbPointer(
      // Solange sich das Konto ändert, ist keine andere Aktion möglich.
      absorbing: isSigningOut || isDeletingAccount,
      child: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(cardMargin),
            child: Column(
              spacing: cardSpacing,
              children: [
                const AccountSection(),
                const GeneralSection(),
                const LegalSection(),
                MoreSection(
                  isSigningOut: isSigningOut,
                  isDeletingAccount: isDeletingAccount,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
