import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/utils/user/input_validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/icon_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/cards/auth_form_card.dart';
import '../widgets/input_fields/password_field.dart';
import '../widgets/layout/auth_scaffold.dart';

/// Legt nach dem Klick auf den Link aus der E-Mail ein neues Passwort fest.
///
/// Danach ist der Benutzer direkt angemeldet. Bricht er ab, wird er abgemeldet.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _savePassword() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthPasswordUpdateRequested(password: _passwordController.text),
      );
    }
  }

  void _cancel() {
    context.read<AuthBloc>().add(const AuthSignOutRequested());
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    final t = AppLocalizations.of(context);
    if (state is AuthFailure) {
      showAppSnackBar(context, message: t.translate(state.messageKey));
    } else if (state is AuthSuccess) {
      showAppSnackBar(
        context,
        message: t.translate('auth_password_updated'),
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _cancel();
        }
      },
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.passwordUpdate,
        listener: _onAuthStateChanged,
        child: AuthScaffold(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IconHeader(
                icon: Icons.lock_reset_rounded,
                title: t.translate('auth_new_password_title'),
                subtitle: t.translate('auth_new_password_subtitle'),
              ),
              const SizedBox(height: 24.0),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) => IgnorePointer(
                  ignoring: state is AuthLoading,
                  child: AuthFormCard(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PasswordField(
                            controller: _passwordController,
                            label: t.translate('auth_new_password'),
                            helperText: t
                                .translate('auth_password_helper')
                                .replaceAll('{count}', '$minPasswordLength'),
                            isNewPassword: true,
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 16.0),
                          PasswordField(
                            controller: _confirmationController,
                            label: t.translate('auth_confirm_new_password'),
                            isNewPassword: true,
                            validator: (input) =>
                                input == _passwordController.text
                                ? null
                                : 'auth_passwords_do_not_match_error',
                            onSubmitted: _savePassword,
                          ),
                          const SizedBox(height: 16.0),
                          AppButton(
                            text: t.translate('auth_save_password'),
                            isLoading:
                                state ==
                                const AuthLoading(AuthAction.passwordUpdate),
                            onPressed: _savePassword,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              TextButton(
                onPressed: _cancel,
                child: Text(t.translate('auth_cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
