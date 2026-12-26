import 'package:equatable/equatable.dart';

/// Speichert, ob der Benutzer das Onboarding bereits abgeschlossen hat.
class OnboardingStatus extends Equatable {
  final bool isCompleted;

  const OnboardingStatus({required this.isCompleted});

  @override
  List<Object?> get props => [isCompleted];
}
