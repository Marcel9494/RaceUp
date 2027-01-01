import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/app_info_repository.dart';
import 'app_info_event.dart';
import 'app_info_state.dart';

/// Lädt die Version der installierten App.
class AppInfoBloc extends Bloc<AppInfoEvent, AppInfoState> {
  final AppInfoRepository appInfoRepository;

  AppInfoBloc({required this.appInfoRepository})
    : super(const AppInfoInitial()) {
    on<LoadAppInfo>(_onLoadAppInfo);
  }

  Future<void> _onLoadAppInfo(
    LoadAppInfo event,
    Emitter<AppInfoState> emit,
  ) async {
    emit(const AppInfoLoading());
    try {
      emit(AppInfoLoaded(appInfo: await appInfoRepository.loadAppInfo()));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const AppInfoFailure());
    }
  }
}
