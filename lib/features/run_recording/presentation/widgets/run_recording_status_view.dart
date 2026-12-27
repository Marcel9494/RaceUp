import 'package:flutter/material.dart';

import '../../../../blocs/run_recording/run_recording_state.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/icon_header.dart';
import '../../../../l10n/app_localizations.dart';

/// Ansicht, solange noch kein Lauf aufgezeichnet wird.
///
/// Zeigt die Suche nach dem GPS-Signal oder warum es keinen Lauf gibt.
class RunRecordingStatusView extends StatelessWidget {
  final RunRecordingState state;
  final VoidCallback onRetryPressed;
  final VoidCallback onClosePressed;

  const RunRecordingStatusView({
    super.key,
    required this.state,
    required this.onRetryPressed,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final state = this.state;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state is RunRecordingFailure) ...[
                IconHeader(
                  icon: Icons.location_off_rounded,
                  title: t.translate('run_recording_failure_title'),
                  subtitle: t.translate(state.messageKey),
                ),
                const SizedBox(height: 24.0),
                FilledButton(
                  onPressed: onRetryPressed,
                  child: Text(t.translate('run_recording_start_again')),
                ),
              ] else ...[
                IconHeader(
                  icon: Icons.gps_fixed_rounded,
                  title: t.translate('run_recording_starting_title'),
                  subtitle: t.translate('run_recording_starting_description'),
                ),
                const SizedBox(height: 24.0),
                const Center(child: CircularProgressIndicator()),
              ],
              const SizedBox(height: 16.0),
              TextButton(
                onPressed: onClosePressed,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.mutedText,
                ),
                child: Text(t.translate('run_recording_cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
