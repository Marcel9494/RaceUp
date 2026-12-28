import 'package:equatable/equatable.dart';

import '../../data/helper_models/profile/user_profile.dart';

sealed class UserProfileState extends Equatable {
  const UserProfileState();

  @override
  List<Object?> get props => [];
}

final class UserProfileInitial extends UserProfileState {
  const UserProfileInitial();
}

final class UserProfileLoading extends UserProfileState {
  const UserProfileLoading();
}

final class UserProfileLoaded extends UserProfileState {
  final UserProfile profile;

  const UserProfileLoaded({required this.profile});

  @override
  List<Object?> get props => [profile];
}

/// Das Profil konnte nicht geladen werden.
final class UserProfileFailure extends UserProfileState {
  const UserProfileFailure();
}
