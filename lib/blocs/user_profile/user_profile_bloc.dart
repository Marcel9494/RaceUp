import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/statistics/achievement_calculator.dart';
import '../../core/utils/statistics/activity_statistics.dart';
import '../../data/helper_models/profile/user_profile.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/repositories/club_repository.dart';
import '../../data/repositories/league_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'user_profile_event.dart';
import 'user_profile_state.dart';

/// Stellt die Informationen für die Profilseite eines Benutzers zusammen.
///
/// Das eigene Konto verwaltet der UserBloc.
class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final UserRepository userRepository;
  final ActivityRepository activityRepository;
  final LeagueRepository leagueRepository;
  final ClubRepository clubRepository;
  final DateTime Function() _now;

  UserProfileBloc({
    required this.userRepository,
    required this.activityRepository,
    required this.leagueRepository,
    required this.clubRepository,
    DateTime Function() now = DateTime.now,
  }) : _now = now,
       super(const UserProfileInitial()) {
    on<LoadUserProfile>(_onLoadUserProfile);
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<UserProfileState> emit,
  ) async {
    emit(const UserProfileLoading());
    try {
      final (user, activityHistory, leagueCareer, club) = await (
        userRepository.loadUser(event.userId),
        activityRepository.loadActivityHistory(event.userId),
        leagueRepository.loadLeagueCareer(event.userId),
        clubRepository.loadMembership(event.userId),
      ).wait;
      final activities = activityHistory.activities;
      emit(
        UserProfileLoaded(
          profile: UserProfile(
            registeredAt: user.createdAt,
            countryCode: user.countryCode,
            club: club,
            leagueCareer: leagueCareer,
            achievements: calculateAchievements(
              activityHistory: activityHistory,
              leagueCareer: leagueCareer,
              club: club,
            ),
            statistics: calculateUserStatistics(activities),
            seasons: calculateSeasonStatistics(activities, now: _now()),
            runs: activities.reversed.toList(),
            hasTestStatistics: activityHistory.isTestData,
          ),
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(const UserProfileFailure());
    }
  }
}
