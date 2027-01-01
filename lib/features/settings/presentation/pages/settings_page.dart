import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../l10n/app_localizations.dart';

/// Einstellungen der App.
///
/// Nach dem Abmelden schließt die AuthenticationGatePage diese Seite.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is AuthFailure) {
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).translate(state.messageKey),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('settings_title'))),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: _onAuthStateChanged,
        builder: (context, state) => ListView(
          children: [
            ListTile(
              enabled: state is! AuthLoading,
              leading: const Icon(Icons.logout_rounded),
              title: Text(t.translate('auth_sign_out')),
              onTap: () =>
                  context.read<AuthBloc>().add(const AuthSignOutRequested()),
            ),
          ],
        ),
      ),
    );
  }
}
