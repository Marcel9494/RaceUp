import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/account/account_bloc.dart';
import '../../../../blocs/account/account_state.dart';
import '../../../../blocs/feedback/feedback_bloc.dart';
import '../../../../blocs/feedback/feedback_event.dart';
import '../../../../blocs/feedback/feedback_state.dart';
import '../../../../core/consts/layout_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/utils/user/input_validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../data/helper_models/feedback_type.dart';
import '../../../../l10n/app_localizations.dart';

/// Formular für Feedback und Bug-Meldungen.
class FeedbackPage extends StatefulWidget {
  final FeedbackType type;

  const FeedbackPage({super.key, required this.type});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      context.read<FeedbackBloc>().add(
        SendFeedback(
          type: widget.type,
          title: _titleController.text,
          message: _messageController.text,
          email: _emailController.text,
        ),
      );
    }
  }

  void _onFeedbackStateChanged(BuildContext context, FeedbackState state) {
    final t = AppLocalizations.of(context);
    if (state is FeedbackFailure) {
      showAppSnackBar(context, message: t.translate('feedback_send_error'));
    } else if (state is FeedbackSuccess) {
      showAppSnackBar(
        context,
        message: t.translate(widget.type.sentMessageKey),
        isError: false,
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate(widget.type.titleKey))),
      body: BlocConsumer<FeedbackBloc, FeedbackState>(
        listener: _onFeedbackStateChanged,
        builder: (context, state) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(cardMargin),
              child: SurfaceCard(
                child: Form(
                  key: _formKey,
                  child: _buildForm(t, isLoading: state is FeedbackLoading),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(AppLocalizations t, {required bool isLoading}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.translate(widget.type.descriptionKey),
          style: const TextStyle(fontSize: 14.0, height: 1.4),
        ),
        const SizedBox(height: 16.0),
        AppTextField(
          controller: _titleController,
          label: t.translate('feedback_subject'),
          icon: Icons.title_rounded,
          validator: validateFeedbackTitleInput,
          maxLength: maxFeedbackTitleLength,
        ),
        const SizedBox(height: 12.0),
        _buildEmailField(t),
        _buildMessageField(t),
        const SizedBox(height: 4.0),
        Text(
          t.translate('feedback_device_info'),
          style: const TextStyle(
            fontSize: 12.0,
            height: 1.4,
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(height: 16.0),
        AppButton(
          text: t.translate('feedback_send'),
          isLoading: isLoading,
          onPressed: _submit,
        ),
      ],
    );
  }

  /// Nur für Gäste. Bei allen anderen ist die Adresse über das Konto bekannt.
  Widget _buildEmailField(AppLocalizations t) {
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) => state.account?.isGuest ?? false
          ? Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: AppTextField.email(
                controller: _emailController,
                label: t.translate('feedback_email'),
                validator: validateOptionalEmailInput,
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildMessageField(AppLocalizations t) {
    return TextFormField(
      controller: _messageController,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      minLines: 6,
      maxLines: 12,
      maxLength: maxFeedbackMessageLength,
      validator: (input) {
        final errorKey = validateFeedbackMessageInput(input);
        return errorKey == null ? null : t.translate(errorKey);
      },
      decoration: InputDecoration(
        labelText: t.translate('feedback_message'),
        alignLabelWithHint: true,
      ),
    );
  }
}
