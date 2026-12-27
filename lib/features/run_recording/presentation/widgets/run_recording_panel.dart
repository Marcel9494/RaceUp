import 'package:flutter/material.dart';

import '../../../../blocs/run_recording/run_recording_state.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/pace_calculator.dart';
import '../../../../core/widgets/run_stats_row.dart';
import '../../../../data/helper_models/run_recording.dart';
import '../../../../l10n/app_localizations.dart';

/// Bereich unter der Karte mit den Werten des Laufs und den passenden Aktionen.
///
/// Nach dem Beenden zeigt er die Zusammenfassung des Laufs.
class RunRecordingPanel extends StatelessWidget {
  final RunRecordingState state;
  final RunRecording recording;
  final VoidCallback onFinishPressed;
  final VoidCallback onSavePressed;
  final VoidCallback onDiscardPressed;
  final VoidCallback onClosePressed;

  const RunRecordingPanel({
    super.key,
    required this.state,
    required this.recording,
    required this.onFinishPressed,
    required this.onSavePressed,
    required this.onDiscardPressed,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final state = this.state;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t.translate(_titleKey),
                style: const TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (state is RunRecordingSaveFailure) ...[
                const SizedBox(height: 4.0),
                Text(
                  t.translate('run_recording_save_error'),
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
              const SizedBox(height: 16.0),
              RunStatsRow(
                distanceInMeters: recording.distanceInMeters,
                duration: recording.duration,
                pace: state is RunRecordingInProgress
                    ? state.currentPace
                    : calculatePace(
                        recording.duration,
                        recording.distanceInMeters,
                      ),
                valueFontSize: 26.0,
              ),
              const SizedBox(height: 20.0),
              ..._buildActions(t),
            ],
          ),
        ),
      ),
    );
  }

  String get _titleKey => switch (state) {
    RunRecordingSaving() => 'run_recording_saving_title',
    RunRecordingSaved() => 'run_recording_saved_title',
    RunRecordingSaveFailure() => 'run_recording_save_failure_title',
    _ => 'run_recording_in_progress_title',
  };

  List<Widget> _buildActions(AppLocalizations t) {
    return switch (state) {
      RunRecordingSaving() => const [
        SizedBox(
          height: 48.0,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      RunRecordingSaved() => [
        FilledButton(
          onPressed: onClosePressed,
          child: Text(t.translate('run_recording_close')),
        ),
      ],
      RunRecordingSaveFailure() => [
        FilledButton(
          onPressed: onSavePressed,
          child: Text(t.translate('run_recording_save_again')),
        ),
        const SizedBox(height: 4.0),
        TextButton(
          onPressed: onDiscardPressed,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: Text(t.translate('run_recording_discard')),
        ),
      ],
      _ => [
        FilledButton.icon(
          onPressed: onFinishPressed,
          icon: const Icon(Icons.stop_rounded),
          label: Text(t.translate('run_recording_finish')),
        ),
      ],
    };
  }
}
