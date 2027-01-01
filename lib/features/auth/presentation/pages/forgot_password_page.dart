import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../blocs/auth/auth_state.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/icon_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/buttons/auth_switch_prompt.dart';
import '../widgets/cards/auth_form_card.dart';
import '../widgets/layout/auth_scaffold.dart';
import '../widgets/layout/email_sent_view.dart';

/// Fordert per E-Mail einen Link zum Zurücksetzen des Passworts an.
class ForgotPasswordPage extends StatefulWidget {
  /// Auf der Login-Seite schon eingegebene E-Mail-Adresse.
  final String initialEmail;

  const ForgotPasswordPage({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );

  /// Nach dem Versand wird statt des Formulars eine Bestätigung angezeigt.
  bool _isEmailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _requestLink() {
    context.read<AuthBloc>().add(
      AuthPasswordResetRequested(email: _emailController.text),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      _requestLink();
    }
  }

  /// Nach einem abgelaufenen Link liegt unter dieser Seite die Registrierung
  /// statt des Logins.
  void _goToLogin() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      loginRoute,
      (route) => route.isFirst,
    );
  }

  void _onAuthStateChanged(BuildContext context, AuthState state) {
    final t = AppLocalizations.of(context);
    if (state is AuthFailure) {
      showAppSnackBar(context, message: t.translate(state.messageKey));
    } else if (state is AuthSuccess) {
      if (_isEmailSent) {
        showAppSnackBar(
          context,
          message: t.translate('auth_reset_email_sent'),
          isError: false,
        );
      } else {
        setState(() => _isEmailSent = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current.action == AuthAction.passwordReset,
      listener: _onAuthStateChanged,
      child: AuthScaffold(
        onBackPressed: () => Navigator.of(context).pop(),
        child: AnimatedSwitcher(
          duration: pageTransitionDuration,
          child: _isEmailSent
              ? EmailSentView(
                  title: t.translate('auth_reset_email_sent_title'),
                  description: t
                      .translate('auth_reset_email_sent_description')
                      .replaceAll('{email}', _emailController.text.trim()),
                  onBackToLogin: _goToLogin,
                  onResend: _requestLink,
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
        IconHeader(
          icon: Icons.lock_reset_rounded,
          title: t.translate('auth_forgot_password'),
          subtitle: t.translate('auth_forgot_password_subtitle'),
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
                    AppTextField.email(
                      controller: _emailController,
                      label: t.translate('auth_email'),
                      textInputAction: TextInputAction.done,
                      onSubmitted: _submit,
                    ),
                    const SizedBox(height: 16.0),
                    AppButton(
                      text: t.translate('auth_send_link'),
                      isLoading:
                          state == const AuthLoading(AuthAction.passwordReset),
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        AuthSwitchPrompt(
          question: t.translate('auth_remembered_password_question'),
          actionText: t.translate('auth_back_to_login'),
          onPressed: _goToLogin,
        ),
      ],
    );
  }
}
