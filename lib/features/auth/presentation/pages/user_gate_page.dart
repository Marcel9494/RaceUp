import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/account/account_bloc.dart';
import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/settings/settings_bloc.dart';
import '../../../../blocs/user/user_bloc.dart';
import '../../../../blocs/user/user_event.dart';
import '../../../../blocs/user/user_state.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/utils/user/locale_code.dart';
import '../../../../core/widgets/sign_out_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../widgets/layout/auth_scaffold.dart';
import 'tracking_hint_page.dart';

/// Lädt das Profil des angemeldeten Benutzers.
///
/// Nach der Registrierung folgt einmalig der Hinweis auf das automatische
/// Lauftracking, danach die Weltkarte als Startseite.
class UserGatePage extends StatefulWidget {
  final String userId;

  const UserGatePage({super.key, required this.userId});

  @override
  State<UserGatePage> createState() => _UserGatePageState();
}

class _UserGatePageState extends State<UserGatePage> {
  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    context.read<UserBloc>().add(
      LoadUser(
        userId: widget.userId,
        deviceLocale: deviceLocaleCode(
          languageCode:
              context.read<SettingsBloc>().state.settings.languageCode,
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    final isConfirmed = await showSignOutDialog(
      context,
      isGuest: context.read<AccountBloc>().state.account?.isGuest ?? false,
    );
    if (isConfirmed && mounted) {
      context.read<AuthBloc>().add(const AuthSignOutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) => AnimatedSwitcher(
        duration: pageTransitionDuration,
        child: switch (state) {
          UserFailure() => _buildError(context),
          // Direkt nach einem Kontowechsel ist noch das alte Profil geladen.
          UserLoaded(:final user) when user.id == widget.userId =>
            user.hasTrackingHintSeen
                ? HomePage(user: user)
                : const TrackingHintPage(),
          _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
        },
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final t = AppLocalizations.of(context);

    return AuthScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.translate('auth_load_user_error'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16.0, height: 1.5),
          ),
          const SizedBox(height: 24.0),
          FilledButton(
            onPressed: _loadUser,
            child: Text(t.translate('auth_retry')),
          ),
          const SizedBox(height: 8.0),
          TextButton(
            onPressed: _signOut,
            child: Text(t.translate('auth_sign_out')),
          ),
        ],
      ),
    );
  }
}
