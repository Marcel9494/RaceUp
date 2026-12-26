import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/helper_models/onboarding_status.dart';
import '../../data/repositories/onboarding_repository.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final OnboardingRepository onboardingRepository;

  OnboardingBloc({required this.onboardingRepository})
    : super(const OnboardingInitial()) {
    on<LoadOnboarding>(_onLoadOnboarding);
    on<ChangeOnboardingPage>(_onChangeOnboardingPage);
    on<CompleteOnboarding>(_onCompleteOnboarding);
  }

  Future<void> _onLoadOnboarding(
    LoadOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(const OnboardingLoading());
    try {
      final onboardingStatus = await onboardingRepository
          .loadOnboardingStatus();
      emit(OnboardingLoaded(onboardingStatus: onboardingStatus));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const OnboardingFailure());
    }
  }

  void _onChangeOnboardingPage(
    ChangeOnboardingPage event,
    Emitter<OnboardingState> emit,
  ) {
    final currentState = state;
    if (currentState is OnboardingLoaded) {
      emit(currentState.copyWith(currentPage: event.page));
    }
  }

  Future<void> _onCompleteOnboarding(
    CompleteOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    final currentState = state;
    if (currentState is! OnboardingLoaded) {
      return;
    }

    const completedStatus = OnboardingStatus(isCompleted: true);
    var hasSaveFailed = false;
    try {
      await onboardingRepository.saveOnboardingStatus(completedStatus);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      hasSaveFailed = true;
    }
    emit(
      currentState.copyWith(
        onboardingStatus: completedStatus,
        hasSaveFailed: hasSaveFailed,
      ),
    );
  }
}
