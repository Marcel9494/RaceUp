import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/run_repository.dart';
import 'run_event.dart';
import 'run_state.dart';

class RunBloc extends Bloc<RunEvent, RunState> {
  final RunRepository runRepository;

  RunBloc({required this.runRepository}) : super(const RunInitial()) {
    on<LoadRuns>(_onLoadRuns);
  }

  Future<void> _onLoadRuns(LoadRuns event, Emitter<RunState> emit) async {
    emit(const RunLoading());
    try {
      emit(RunLoaded(runs: await runRepository.loadRuns(center: event.center)));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const RunFailure());
    }
  }
}
