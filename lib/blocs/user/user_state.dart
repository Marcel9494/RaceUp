import 'package:equatable/equatable.dart';

import '../../data/models/user.dart';

sealed class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

final class UserInitial extends UserState {
  const UserInitial();
}

final class UserLoading extends UserState {
  const UserLoading();
}

final class UserLoaded extends UserState {
  final User user;

  const UserLoaded({required this.user});

  @override
  List<Object?> get props => [user];
}

/// Das Profil konnte nicht geladen werden.
final class UserFailure extends UserState {
  const UserFailure();
}
