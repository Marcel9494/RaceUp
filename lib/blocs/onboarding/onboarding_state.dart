import 'package:equatable/equatable.dart';

import '../../data/helper_models/onboarding_status.dart';

sealed class OnboardingState extends Equatable {
  const OnboardingState();

  @override
  List<Object?> get props => [];
}

final class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();
}

final class OnboardingLoading extends OnboardingState {
  const OnboardingLoading();
}

final class OnboardingLoaded extends OnboardingState {
  final OnboardingStatus onboardingStatus;

  /// Index der aktuell angezeigten Onboarding-Seite.
  final int currentPage;

  /// `true`, wenn der Abschluss nicht gespeichert werden konnte. Der Benutzer
  /// kommt trotzdem weiter, sieht das Onboarding beim nächsten Start aber erneut.
  final bool hasSaveFailed;

  const OnboardingLoaded({
    required this.onboardingStatus,
    this.currentPage = 0,
    this.hasSaveFailed = false,
  });

  OnboardingLoaded copyWith({
    OnboardingStatus? onboardingStatus,
    int? currentPage,
    bool? hasSaveFailed,
  }) {
    return OnboardingLoaded(
      onboardingStatus: onboardingStatus ?? this.onboardingStatus,
      currentPage: currentPage ?? this.currentPage,
      hasSaveFailed: hasSaveFailed ?? this.hasSaveFailed,
    );
  }

  @override
  List<Object?> get props => [onboardingStatus, currentPage, hasSaveFailed];
}

/// Der Onboarding-Status konnte nicht geladen werden.
final class OnboardingFailure extends OnboardingState {
  const OnboardingFailure();
}
