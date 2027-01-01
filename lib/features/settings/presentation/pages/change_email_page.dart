import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/account/account_bloc.dart';
import '../../../../blocs/account/account_event.dart';
import '../../../../blocs/account/account_state.dart';
import '../../../../core/consts/layout_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/utils/user/input_validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../l10n/app_localizations.dart';

/// Ändert die E-Mail-Adresse, mit der sich der Benutzer anmeldet.
///
/// Die neue Adresse gilt erst, wenn er sie per E-Mail bestätigt hat.
class ChangeEmailPage extends StatefulWidget {
  const ChangeEmailPage({super.key});

  @override
  State<ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends State<ChangeEmailPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<AccountBloc>().add(
        ChangeEmail(email: _emailController.text),
      );
    }
  }

  void _onAccountStateChanged(BuildContext context, AccountState state) {
    final t = AppLocalizations.of(context);
    if (state is AccountFailure) {
      showAppSnackBar(context, message: t.translate(state.messageKey));
    } else if (state is AccountLoaded) {
      showAppSnackBar(
        context,
        message: t.translate('change_email_sent'),
        isError: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('settings_change_email'))),
      body: BlocConsumer<AccountBloc, AccountState>(
        listenWhen: (previous, current) => previous is AccountLoading,
        listener: _onAccountStateChanged,
        builder: (context, state) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(cardMargin),
              child: Column(
                spacing: cardSpacing,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CurrentEmailCard(
                    email: state.account?.email ?? '',
                    pendingEmail: state.account?.pendingEmail,
                  ),
                  _buildForm(t, state),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations t, AccountState state) {
    return SurfaceCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.translate('change_email_description'),
              style: const TextStyle(
                fontSize: 14.0,
                height: 1.4,
                color: AppColors.mutedText,
              ),
            ),
            const SizedBox(height: 16.0),
            AppTextField.email(
              controller: _emailController,
              label: t.translate('change_email_new'),
              validator: (input) => validateNewEmailInput(
                input,
                currentEmail: state.account?.email,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
            ),
            const SizedBox(height: 16.0),
            AppButton(
              text: t.translate('change_email_button'),
              isLoading: state is AccountLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// Aktuelle E-Mail-Adresse und die neue, solange ihre Bestätigung fehlt.
class _CurrentEmailCard extends StatelessWidget {
  final String email;
  final String? pendingEmail;

  const _CurrentEmailCard({required this.email, required this.pendingEmail});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pendingEmail = this.pendingEmail;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.translate('change_email_current'),
            style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
          ),
          const SizedBox(height: 2.0),
          Text(
            email,
            style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w700),
          ),
          if (pendingEmail != null) ...[
            const Divider(height: 25.0, color: AppColors.outline),
            _buildPendingEmail(t, pendingEmail),
          ],
        ],
      ),
    );
  }

  Widget _buildPendingEmail(AppLocalizations t, String pendingEmail) {
    return Row(
      children: [
        const Icon(Icons.mark_email_unread_rounded, color: AppColors.accent),
        const SizedBox(width: 14.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.translate('change_email_pending_title'),
                style: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                t
                    .translate('change_email_pending_description')
                    .replaceAll('{email}', pendingEmail),
                style: const TextStyle(
                  fontSize: 13.0,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
