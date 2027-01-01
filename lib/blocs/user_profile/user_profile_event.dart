import 'package:equatable/equatable.dart';

sealed class UserProfileEvent extends Equatable {
  const UserProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt alle Informationen für die Profilseite eines Benutzers.
final class LoadUserProfile extends UserProfileEvent {
  final String userId;

  const LoadUserProfile({required this.userId});

  @override
  List<Object?> get props => [userId];
}
