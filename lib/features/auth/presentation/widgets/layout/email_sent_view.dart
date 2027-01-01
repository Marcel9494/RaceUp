import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../blocs/auth/auth_bloc.dart';
import '../../../../../blocs/auth/auth_state.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/icon_header.dart';
import '../../../../../l10n/app_localizations.dart';
import '../buttons/auth_switch_prompt.dart';

/// Hinweis nach dem Versand einer E-Mail, die sich erneut anfordern lässt.
class EmailSentView extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onBackToLogin;
  final VoidCallback onResend;

  const EmailSentView({
    super.key,
    required this.title,
    required this.description,
    required this.onBackToLogin,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IconHeader(
          icon: Icons.mark_email_read_rounded,
          title: title,
          subtitle: description,
        ),
        const SizedBox(height: 24.0),
        AppButton(
          text: t.translate('auth_back_to_login'),
          onPressed: onBackToLogin,
        ),
        const SizedBox(height: 8.0),
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) => AuthSwitchPrompt(
            question: t.translate('auth_no_email_received_question'),
            actionText: t.translate('auth_resend_link'),
            onPressed: state is AuthLoading ? null : onResend,
          ),
        ),
      ],
    );
  }
}
