import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/user/user_bloc.dart';
import '../../../../blocs/user/user_event.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/icon_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/layout/auth_scaffold.dart';

/// Letzter Schritt der Registrierung: Hinweis, dass sich RaceUp mit einer App
/// für automatisches Lauftracking verknüpfen lässt.
class TrackingHintPage extends StatelessWidget {
  const TrackingHintPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return AuthScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IconHeader(
            icon: Icons.watch_rounded,
            title: t.translate('auth_tracking_hint_title'),
            subtitle: t.translate('auth_tracking_hint_description'),
          ),
          const SizedBox(height: 16.0),
          Text(
            t.translate('auth_tracking_hint_settings'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.0,
              height: 1.4,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: 24.0),
          AppButton(
            text: t.translate('auth_tracking_hint_button'),
            onPressed: () =>
                context.read<UserBloc>().add(const CompleteTrackingHint()),
          ),
        ],
      ),
    );
  }
}
