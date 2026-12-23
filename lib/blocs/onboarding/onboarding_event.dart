import 'package:equatable/equatable.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt beim Start der App, ob das Onboarding schon abgeschlossen wurde.
final class LoadOnboarding extends OnboardingEvent {
  const LoadOnboarding();
}

/// Der Benutzer hat zu einer anderen Onboarding-Seite gewechselt.
final class ChangeOnboardingPage extends OnboardingEvent {
  final int page;

  const ChangeOnboardingPage({required this.page});

  @override
  List<Object?> get props => [page];
}

/// Der Benutzer hat das Onboarding beendet oder übersprungen.
final class CompleteOnboarding extends OnboardingEvent {
  const CompleteOnboarding();
}
