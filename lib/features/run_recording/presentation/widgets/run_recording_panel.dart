import 'package:flutter/material.dart';

import '../../../../blocs/run_recording/run_recording_state.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/activity/pace_calculator.dart';
import '../../../../core/widgets/run_stats_row.dart';
import '../../../../l10n/app_localizations.dart';

/// Bereich unter der Karte mit den Werten des Laufs und den passenden Aktionen.
///
/// Vor dem Lauf lässt er sich hier starten, danach zeigt der Bereich die
/// Zusammenfassung.
class RunRecordingPanel extends StatelessWidget {
  final RunRecordingState state;
  final VoidCallback onStartPressed;
  final VoidCallback onFinishPressed;
  final VoidCallback onSavePressed;
  final VoidCallback onDiscardPressed;
  final VoidCallback onClosePressed;

  const RunRecordingPanel({
    super.key,
    required this.state,
    required this.onStartPressed,
    required this.onFinishPressed,
    required this.onSavePressed,
    required this.onDiscardPressed,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final state = this.state;
    final recording = state.recording;
    final descriptionKey = _descriptionKey;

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
              if (descriptionKey != null) ...[
                const SizedBox(height: 4.0),
                Text(
                  t.translate(descriptionKey),
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ],
              if (recording != null) ...[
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
              ],
              const SizedBox(height: 20.0),
              ..._buildActions(t),
            ],
          ),
        ),
      ),
    );
  }

  String get _titleKey => switch (state) {
    RunRecordingReady() => 'run_recording_ready_title',
    RunRecordingSaving() => 'run_recording_saving_title',
    RunRecordingSaved() => 'run_recording_saved_title',
    RunRecordingSaveFailure() => 'run_recording_save_failure_title',
    _ => 'run_recording_in_progress_title',
  };

  String? get _descriptionKey => switch (state) {
    RunRecordingReady() => 'run_recording_ready_description',
    RunRecordingSaveFailure() => 'run_recording_save_error',
    _ => null,
  };

  List<Widget> _buildActions(AppLocalizations t) {
    return switch (state) {
      RunRecordingReady() => [
        FilledButton.icon(
          onPressed: onStartPressed,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(t.translate('run_recording_start')),
        ),
        const SizedBox(height: 4.0),
        TextButton(
          onPressed: onClosePressed,
          style: TextButton.styleFrom(foregroundColor: AppColors.mutedText),
          child: Text(t.translate('run_recording_cancel')),
        ),
      ],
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
