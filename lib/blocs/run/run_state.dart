import 'package:equatable/equatable.dart';

import '../../data/models/run.dart';

sealed class RunState extends Equatable {
  const RunState();

  @override
  List<Object?> get props => [];
}

final class RunInitial extends RunState {
  const RunInitial();
}

final class RunLoading extends RunState {
  const RunLoading();
}

final class RunLoaded extends RunState {
  final List<Run> runs;

  const RunLoaded({required this.runs});

  @override
  List<Object?> get props => [runs];
}

/// Die Läufe konnten nicht geladen werden.
final class RunFailure extends RunState {
  const RunFailure();
}
