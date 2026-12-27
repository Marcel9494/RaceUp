import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/run/run_bloc.dart';
import '../../../../blocs/run/run_event.dart';
import '../../../../blocs/run_recording/run_recording_bloc.dart';
import '../../../../blocs/run_recording/run_recording_event.dart';
import '../../../../blocs/run_recording/run_recording_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/dialogs/run_recording_dialogs.dart';
import '../widgets/run_recording_panel.dart';
import '../widgets/run_recording_status_view.dart';
import '../widgets/run_route_map.dart';

/// Zeichnet einen Lauf auf und zeigt danach seine Zusammenfassung.
///
/// Beginnt direkt beim Öffnen.
class RunRecordingPage extends StatefulWidget {
  const RunRecordingPage({super.key});

  @override
  State<RunRecordingPage> createState() => _RunRecordingPageState();
}

class _RunRecordingPageState extends State<RunRecordingPage> {
  @override
  void initState() {
    super.initState();
    // Die Übersetzungen stehen erst nach dem ersten Aufbau bereit.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _start();
      }
    });
  }

  void _start() {
    final t = AppLocalizations.of(context);
    context.read<RunRecordingBloc>().add(
      StartRunRecording(
        notificationTitle: t.translate('run_recording_notification_title'),
        notificationText: t.translate('run_recording_notification_text'),
      ),
    );
  }

  void _onStateChanged(BuildContext context, RunRecordingState state) {
    if (state is RunRecordingSaved) {
      // Zeigt den neuen Lauf auch auf der Weltkarte.
      context.read<RunBloc>().add(
        LoadRuns(center: state.recording!.route.first),
      );
    }
  }

  void _close() => Navigator.of(context).pop();

  Future<void> _finish() async {
    final choice = await showFinishRunDialog(context);
    if (!mounted) {
      return;
    }
    switch (choice) {
      case FinishRunChoice.finish:
        context.read<RunRecordingBloc>().add(const FinishRunRecording());
      case FinishRunChoice.discard:
        await _discard();
      case null:
        return;
    }
  }

  Future<void> _discard() async {
    final isDiscarded = await showDiscardRunDialog(context);
    if (isDiscarded && mounted) {
      _close();
    }
  }

  void _onBackPressed(RunRecordingState state) {
    if (state is RunRecordingInProgress) {
      _finish();
    } else if (state is RunRecordingSaveFailure) {
      _discard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RunRecordingBloc, RunRecordingState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final recording = state.recording;

        return PopScope(
          // Ein Lauf geht nicht verloren, nur weil die Zurück-Taste gedrückt
          // wurde.
          canPop: recording == null || state is RunRecordingSaved,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _onBackPressed(state);
            }
          },
          child: Scaffold(
            body: recording == null
                ? RunRecordingStatusView(
                    state: state,
                    onRetryPressed: _start,
                    onClosePressed: _close,
                  )
                : Column(
                    children: [
                      Expanded(
                        child: RunRouteMap(
                          route: recording.route,
                          isFinished: state is! RunRecordingInProgress,
                        ),
                      ),
                      RunRecordingPanel(
                        state: state,
                        recording: recording,
                        onFinishPressed: _finish,
                        onSavePressed: () => context
                            .read<RunRecordingBloc>()
                            .add(const SaveRunRecording()),
                        onDiscardPressed: _discard,
                        onClosePressed: _close,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
