import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/activity/activity_bloc.dart';
import '../../../../blocs/activity/activity_event.dart';
import '../../../../blocs/run_recording/run_recording_bloc.dart';
import '../../../../blocs/run_recording/run_recording_event.dart';
import '../../../../blocs/run_recording/run_recording_state.dart';
import '../../../../core/widgets/route_map.dart';
import '../../../../data/helper_models/recording/tracking_notification.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/dialogs/run_recording_dialogs.dart';
import '../widgets/run_recording_panel.dart';
import '../widgets/run_recording_status_view.dart';

/// Zeichnet einen Lauf auf und zeigt danach seine Zusammenfassung.
///
/// Sucht beim Öffnen das GPS-Signal. Den Lauf startet der Benutzer selbst.
class RunRecordingPage extends StatefulWidget {
  const RunRecordingPage({super.key});

  @override
  State<RunRecordingPage> createState() => _RunRecordingPageState();
}

class _RunRecordingPageState extends State<RunRecordingPage> {
  @override
  void initState() {
    super.initState();
    _prepare();
  }

  void _prepare() {
    context.read<RunRecordingBloc>().add(const PrepareRunRecording());
  }

  void _start() {
    final t = AppLocalizations.of(context);
    context.read<RunRecordingBloc>().add(
      StartRunRecording(
        notification: TrackingNotification(
          title: t.translate('run_recording_notification_title'),
          text: t.translate('run_recording_notification_text'),
        ),
      ),
    );
  }

  void _onStateChanged(BuildContext context, RunRecordingState state) {
    if (state is RunRecordingSaved) {
      // Zeigt den neuen Lauf auch auf der Weltkarte.
      context.read<ActivityBloc>().add(
        LoadActivities(center: state.recording!.route.first),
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
        final hasStarted = state.recording != null;

        return PopScope(
          // Ein Lauf geht nicht verloren, nur weil die Zurück-Taste gedrückt
          // wurde.
          canPop: !hasStarted || state is RunRecordingSaved,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _onBackPressed(state);
            }
          },
          child: Scaffold(
            body: state.route.isEmpty
                ? RunRecordingStatusView(
                    state: state,
                    onRetryPressed: _prepare,
                    onClosePressed: _close,
                  )
                : Column(
                    children: [
                      Expanded(
                        child: RouteMap(
                          route: state.route,
                          isFinished:
                              hasStarted && state is! RunRecordingInProgress,
                        ),
                      ),
                      RunRecordingPanel(
                        state: state,
                        onStartPressed: _start,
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
