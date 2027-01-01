import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/user_profile/user_profile_bloc.dart';
import 'package:race_up/blocs/user_profile/user_profile_event.dart';
import 'package:race_up/blocs/user_profile/user_profile_state.dart';
import 'package:race_up/data/helper_models/achievement/achievement.dart';
import 'package:race_up/data/helper_models/profile/activity_history.dart';
import 'package:race_up/data/helper_models/profile/activity_summary.dart';
import 'package:race_up/data/repositories/club_repository.dart';
import 'package:race_up/data/repositories/league_repository.dart';

import '../fakes/fake_activity_repository.dart';
import '../fakes/fake_user_repository.dart';

void main() {
  late FakeActivityRepository activityRepository;

  setUp(() => activityRepository = FakeActivityRepository());

  Future<UserProfileState> loadProfile() async {
    final bloc = UserProfileBloc(
      userRepository: FakeUserRepository()..locale = 'de_AT',
      activityRepository: activityRepository,
      leagueRepository: LeagueRepository(),
      clubRepository: ClubRepository(),
      now: () => DateTime.utc(2026, 12, 28),
    );
    addTearDown(bloc.close);
    bloc.add(const LoadUserProfile(userId: 'user-1'));
    return bloc.stream.firstWhere((state) => state is! UserProfileLoading);
  }

  test('stellt das Profil aus allen Quellen zusammen', () async {
    activityRepository.activityHistory = ActivityHistory(
      activities: [
        ActivitySummary(
          id: 'activity-1',
          startedAt: DateTime.utc(2026, 11, 3),
          duration: const Duration(minutes: 50),
          distanceInMeters: 10000.0,
        ),
        ActivitySummary(
          id: 'activity-2',
          startedAt: DateTime.utc(2026, 12, 5),
          duration: const Duration(minutes: 30),
          distanceInMeters: 6000.0,
        ),
      ],
    );

    final profile = (await loadProfile() as UserProfileLoaded).profile;
    expect(profile.registeredAt, DateTime.utc(2026, 12, 24));
    expect(profile.countryCode, 'AT');
    expect(profile.club!.club.name, isNotEmpty);
    expect(profile.club!.standings, hasLength(2));
    expect(profile.leagueCareer.standings, hasLength(2));
    expect(profile.achievements, hasLength(Achievement.values.length));
    expect(profile.statistics.runCount, 2);
    expect(profile.seasons, hasLength(2));
    expect(profile.currentSeason.distanceInMeters, 6000.0);
    expect(profile.currentSeason.runCount, 1);
    expect(profile.runs.first.startedAt, DateTime.utc(2026, 12, 5));
    expect(profile.hasTestStatistics, isFalse);
  });

  test('meldet einen Fehler beim Laden', () async {
    activityRepository.isFailing = true;
    expect(await loadProfile(), const UserProfileFailure());
  });
}
