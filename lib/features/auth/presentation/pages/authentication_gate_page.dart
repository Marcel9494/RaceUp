import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/session/session_bloc.dart';
import '../../../../blocs/session/session_state.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/dialogs/show_reset_link_expired_dialog.dart';
import 'register_page.dart';
import 'reset_password_page.dart';
import 'user_gate_page.dart';

/// Zeigt je nach Anmeldung die Registrierung, das Festlegen eines neuen
/// Passworts oder den angemeldeten Bereich.
class AuthenticationGatePage extends StatefulWidget {
  const AuthenticationGatePage({super.key});

  @override
  State<AuthenticationGatePage> createState() => _AuthenticationGatePageState();
}

class _AuthenticationGatePageState extends State<AuthenticationGatePage> {
  /// Zuletzt gemeldeter abgelaufener Link, damit er nur einmal angezeigt wird.
  SessionState? _reportedState;

  @override
  void initState() {
    super.initState();
    // Der Link kann die App geöffnet haben, bevor diese Seite sichtbar war.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _reportExpiredLink(context.read<SessionBloc>().state);
      }
    });
  }

  void _onSessionChanged(BuildContext context, SessionState state) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      // Ein alter Hinweis wäre beim Wechsel auf beiden Seiten zugleich zu
      // sehen. Das führt zu einem Fehler in der Animation von Flutter.
      ScaffoldMessenger.of(context).removeCurrentSnackBar();
      // Schließt Seiten wie den Login, die über dieser Seite liegen.
      navigator.popUntil((route) => route.isFirst);
    }
    _reportExpiredLink(state);
  }

  void _reportExpiredLink(SessionState state) {
    if (state is! SessionSignedOut || identical(state, _reportedState)) {
      return;
    }
    switch (state.expiredLink) {
      case null:
        return;
      case ExpiredLinkType.passwordReset:
        showResetLinkExpiredDialog(context);
      case ExpiredLinkType.login:
        showAppSnackBar(
          context,
          message: AppLocalizations.of(
            context,
          ).translate('auth_login_link_expired'),
        );
    }
    _reportedState = state;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionBloc, SessionState>(
      listener: _onSessionChanged,
      builder: (context, state) => AnimatedSwitcher(
        duration: pageTransitionDuration,
        child: switch (state) {
          SessionInitial() => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          SessionSignedOut() => const RegisterPage(),
          SessionPasswordRecovery() => const ResetPasswordPage(),
          SessionSignedIn(:final userId) => UserGatePage(
            key: ValueKey(userId),
            userId: userId,
          ),
        },
      ),
    );
  }
}
