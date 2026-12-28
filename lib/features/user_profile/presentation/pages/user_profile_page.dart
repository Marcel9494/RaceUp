import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/user_profile/user_profile_bloc.dart';
import '../../../../blocs/user_profile/user_profile_event.dart';
import '../../../../blocs/user_profile/user_profile_state.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../data/helper_models/league/league_scope.dart';
import '../../../../data/helper_models/profile/user_profile.dart';
import '../../../../data/helper_models/user_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/cards/club_card.dart';
import '../widgets/cards/league_history_card.dart';
import '../widgets/cards/league_standing_card.dart';
import '../widgets/cards/statistics_card.dart';
import '../widgets/charts/season_chart_card.dart';
import '../widgets/layout/profile_header.dart';
import '../widgets/layout/profile_section.dart';

/// Profil eines Benutzers mit Club, Ligen, Statistiken und Verläufen.
class UserProfilePage extends StatefulWidget {
  final UserPreview user;

  const UserProfilePage({super.key, required this.user});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    context.read<UserProfileBloc>().add(
      LoadUserProfile(userId: widget.user.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(t.translate('user_profile_title')),
        // Erst beim Scrollen deckend, damit der Farbverlauf dahinter
        // durchscheint.
        backgroundColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.scrolledUnder)
              ? AppColors.background
              : Colors.transparent,
        ),
      ),
      body: Stack(
        children: [
          const AccentGlowBackground(),
          BlocBuilder<UserProfileBloc, UserProfileState>(
            builder: (context, state) => ListView(
              padding:
                  MediaQuery.paddingOf(context) +
                  const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 32.0),
              children: [
                ProfileHeader(
                  name: widget.user.name,
                  registeredAt: state is UserProfileLoaded
                      ? state.profile.registeredAt
                      : null,
                ),
                ...switch (state) {
                  UserProfileLoaded(:final profile) => _buildSections(
                    t,
                    profile,
                  ),
                  UserProfileFailure() => _buildError(t),
                  _ => const [
                    SizedBox(height: 48.0),
                    Center(child: CircularProgressIndicator()),
                  ],
                },
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSections(AppLocalizations t, UserProfile profile) {
    final leagueCareer = profile.leagueCareer;

    return [
      ProfileSection(
        title: t.translate('user_profile_club_section'),
        isTestData: profile.club?.isTestData ?? false,
        child: ClubCard(club: profile.club),
      ),
      ProfileSection(
        title: t.translate('user_profile_league_section'),
        isTestData: leagueCareer.isTestData,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12.0,
            children: [
              for (final scope in LeagueScope.values)
                if (leagueCareer.standings[scope] case final standing?)
                  Expanded(
                    child: LeagueStandingCard(scope: scope, standing: standing),
                  ),
            ],
          ),
        ),
      ),
      ProfileSection(
        title: t.translate('user_profile_statistics_section'),
        isTestData: profile.hasTestStatistics,
        child: StatisticsCard(statistics: profile.statistics),
      ),
      ProfileSection(
        title: t.translate('user_profile_chart_section'),
        isTestData: profile.hasTestStatistics,
        child: SeasonChartCard(seasons: profile.seasons),
      ),
      ProfileSection(
        title: t.translate('user_profile_history_section'),
        isTestData: leagueCareer.isTestData,
        child: LeagueHistoryCard(histories: leagueCareer.histories),
      ),
    ];
  }

  List<Widget> _buildError(AppLocalizations t) {
    return [
      const SizedBox(height: 40.0),
      Text(
        t.translate('user_profile_load_error'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16.0, height: 1.5),
      ),
      const SizedBox(height: 24.0),
      FilledButton(
        onPressed: _loadProfile,
        child: Text(t.translate('user_profile_retry')),
      ),
    ];
  }
}
