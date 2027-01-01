import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../blocs/settings/settings_bloc.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/utils/user/input_validators.dart';
import '../../../../core/utils/user/locale_code.dart';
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

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Sprache der App und Land des Geräts.
  String get _localeCode => deviceLocaleCode(
    languageCode: context.read<SettingsBloc>().state.settings.languageCode,
  );

  void _register() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        locale: _localeCode,
      ),
    );
  }

  void _continueAsGuest() {
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthGuestSignInRequested(locale: _localeCode),
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushNamed(loginRoute);
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    // Der Login liegt über dieser Seite und meldet seine Fehler selbst.
    if (ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    if (state is AuthFailure && state.action != AuthAction.signOut) {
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
      child: AuthScaffold(child: _buildForm(t)),
    );
  }

  Widget _buildForm(AppLocalizations t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IconHeader(
          title: t.translate('auth_register_title'),
          subtitle: t.translate('auth_register_subtitle'),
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
                      AppTextField.name(
                        controller: _nameController,
                        label: t.translate('auth_name'),
                      ),
                      const SizedBox(height: 16.0),
                      AppTextField.email(
                        controller: _emailController,
                        label: t.translate('auth_email'),
                      ),
                      const SizedBox(height: 16.0),
                      PasswordField(
                        controller: _passwordController,
                        label: t.translate('auth_password'),
                        helperText: t
                            .translate('auth_password_helper')
                            .replaceAll('{count}', '$minPasswordLength'),
                        isNewPassword: true,
                        onSubmitted: _register,
                      ),
                      const SizedBox(height: 16.0),
                      AppButton(
                        text: t.translate('auth_register_button'),
                        isLoading:
                            state == const AuthLoading(AuthAction.register),
                        onPressed: _register,
                      ),
                      const SizedBox(height: 12.0),
                      DividerWithText(text: t.translate('auth_or')),
                      const SizedBox(height: 12.0),
                      GoogleSignInButton(
                        text: t.translate('auth_register_with_google'),
                      ),
                      const SizedBox(height: 10.0),
                      AppButton(
                        text: t.translate('auth_continue_as_guest'),
                        isPrimary: false,
                        isLoading:
                            state == const AuthLoading(AuthAction.guestSignIn),
                        onPressed: _continueAsGuest,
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
          question: t.translate('auth_already_registered_question'),
          actionText: t.translate('auth_go_to_login'),
          onPressed: _goToLogin,
        ),
      ],
    );
  }
}
