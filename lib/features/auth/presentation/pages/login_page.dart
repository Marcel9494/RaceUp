import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/icon_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/buttons/auth_switch_prompt.dart';
import '../widgets/buttons/google_sign_in_button.dart';
import '../widgets/cards/auth_form_card.dart';
import '../widgets/deco/divider_with_text.dart';
import '../widgets/input_fields/password_field.dart';
import '../widgets/layout/auth_scaffold.dart';

/// Anmeldung mit einem bestehenden Konto.
///
/// Liegt über der Registrierung. Nach der Anmeldung schließt die
/// AuthenticationGatePage diese Seite.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    if (state is AuthFailure && ModalRoute.of(context)?.isCurrent != false) {
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).translate(state.messageKey),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: _onAuthStateChanged,
      child: AuthScaffold(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IconHeader(
              title: t.translate('auth_login_title'),
              subtitle: t.translate('auth_login_subtitle'),
            ),
            const SizedBox(height: 24.0),
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) => IgnorePointer(
                ignoring: state is AuthLoading,
                child: AuthFormCard(
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppTextField.email(
                            controller: _emailController,
                            label: t.translate('auth_email'),
                          ),
                          const SizedBox(height: 16.0),
                          PasswordField(
                            controller: _passwordController,
                            label: t.translate('auth_password'),
                            onSubmitted: _login,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pushNamed(
                                forgotPasswordRoute,
                                arguments: _emailController.text.trim(),
                              ),
                              child: Text(t.translate('auth_forgot_password')),
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          AppButton(
                            text: t.translate('auth_login_button'),
                            isLoading:
                                state == const AuthLoading(AuthAction.login),
                            onPressed: _login,
                          ),
                          const SizedBox(height: 12.0),
                          DividerWithText(text: t.translate('auth_or')),
                          const SizedBox(height: 12.0),
                          GoogleSignInButton(
                            text: t.translate('auth_login_with_google'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            AuthSwitchPrompt(
              question: t.translate('auth_no_account_question'),
              actionText: t.translate('auth_go_to_register'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
