import 'package:equatable/equatable.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt das Profil des angemeldeten Benutzers.
final class LoadUser extends UserEvent {
  final String userId;

  const LoadUser({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Der Benutzer hat den Hinweis auf das automatische Lauftracking gesehen.
final class CompleteTrackingHint extends UserEvent {
  const CompleteTrackingHint();
}
