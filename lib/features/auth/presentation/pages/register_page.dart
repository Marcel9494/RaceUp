import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/app_snack_bar.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/buttons/auth_button.dart';
import '../widgets/buttons/auth_switch_prompt.dart';
import '../widgets/buttons/google_sign_in_button.dart';
import '../widgets/cards/auth_form_card.dart';
import '../widgets/deco/auth_header.dart';
import '../widgets/deco/divider_with_text.dart';
import '../widgets/input_fields/auth_text_field.dart';
import '../widgets/input_fields/password_field.dart';
import '../widgets/layout/auth_scaffold.dart';
import '../widgets/layout/email_sent_view.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  /// Nach der Registrierung muss zuerst die E-Mail-Adresse bestätigt werden.
  bool _isConfirmationRequired = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        firstName: _firstNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        countryCode: _deviceCountryCode(),
      ),
    );
  }

  /// Land aus den Geräteeinstellungen, z. B. `DE`.
  String? _deviceCountryCode() {
    return View.of(context).platformDispatcher.locale.countryCode;
  }

  void _continueAsGuest() {
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthGuestSignInRequested(countryCode: _deviceCountryCode()),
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
    final t = AppLocalizations.of(context);
    if (state is AuthConfirmationRequired) {
      setState(() => _isConfirmationRequired = true);
    } else if (state is AuthFailure && state.action != AuthAction.signOut) {
      showAppSnackBar(context, message: t.translate(state.messageKey));
    } else if (state == const AuthSuccess(AuthAction.confirmationEmail)) {
      showAppSnackBar(
        context,
        message: t.translate('auth_confirmation_email_sent'),
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listener: _onAuthStateChanged,
      child: AuthScaffold(
        child: AnimatedSwitcher(
          duration: pageTransitionDuration,
          child: _isConfirmationRequired
              ? EmailSentView(
                  title: t.translate('auth_confirmation_title'),
                  description: t
                      .translate('auth_confirmation_description')
                      .replaceAll('{email}', _emailController.text.trim()),
                  onBackToLogin: () {
                    setState(() => _isConfirmationRequired = false);
                    _goToLogin();
                  },
                  onResend: () => context.read<AuthBloc>().add(
                    AuthConfirmationEmailRequested(
                      email: _emailController.text,
                    ),
                  ),
                )
              : _buildForm(t),
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeader(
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
                      AuthTextField.firstName(
                        controller: _firstNameController,
                        label: t.translate('auth_first_name'),
                      ),
                      const SizedBox(height: 16.0),
                      AuthTextField.email(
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
                      AuthButton(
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
                      AuthButton(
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
