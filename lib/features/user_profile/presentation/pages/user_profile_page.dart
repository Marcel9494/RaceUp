import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/user_profile/user_profile_bloc.dart';
import '../../../../blocs/user_profile/user_profile_event.dart';
import '../../../../blocs/user_profile/user_profile_state.dart';
import '../../../../core/consts/layout_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../data/helper_models/league/league_type.dart';
import '../../../../data/helper_models/profile/user_profile.dart';
import '../../../../data/helper_models/user_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/cards/club_card.dart';
import '../widgets/cards/league_standing_row.dart';
import '../widgets/layout/achievement_section.dart';
import '../widgets/layout/profile_background.dart';
import '../widgets/layout/profile_header.dart';
import '../widgets/layout/profile_section.dart';
import '../widgets/layout/profile_tabs.dart';

/// Profil eines Benutzers mit Club, Ligen, Statistiken und Verläufen.
class UserProfilePage extends StatefulWidget {
  final UserPreview user;

  const UserProfilePage({super.key, required this.user});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadProfile() {
    context.read<UserProfileBloc>().add(
      LoadUserProfile(userId: widget.user.id),
    );
  }

  void _openAchievements(UserProfile profile) {
    Navigator.of(
      context,
    ).pushNamed(achievementsRoute, arguments: profile.achievements);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final name = widget.user.name;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(name.isEmpty ? t.translate('user_guest_name') : name),
        // Der Farbverlauf scheint hinter der Leiste durch.
        backgroundColor: Colors.transparent,
        actions: [
          BlocBuilder<UserProfileBloc, UserProfileState>(
            builder: (context, state) => IconButton(
              onPressed: state is UserProfileLoaded
                  ? () => _openAchievements(state.profile)
                  : null,
              tooltip: t.translate('achievement_title'),
              icon: const Icon(Icons.emoji_events_rounded),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ProfileBackground(scrollController: _scrollController),
          SafeArea(
            bottom: false,
            child: BlocBuilder<UserProfileBloc, UserProfileState>(
              builder: (context, state) => switch (state) {
                UserProfileLoaded(:final profile) => ProfileTabs(
                  scrollController: _scrollController,
                  profile: profile,
                  header: _buildHeader(
                    profile: profile,
                    children: _buildSections(t, profile),
                  ),
                ),
                UserProfileFailure() => SingleChildScrollView(
                  child: _buildHeader(children: _buildError(t)),
                ),
                _ => SingleChildScrollView(
                  child: _buildHeader(
                    children: const [
                      SizedBox(height: 48.0),
                      Center(child: CircularProgressIndicator()),
                    ],
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Der Avatar ist schon zu sehen, während das Profil noch lädt.
  Widget _buildHeader({
    UserProfile? profile,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: cardMargin),
            child: SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(name: widget.user.name, profile: profile),
                  if (profile != null) ...[
                    const Divider(height: 28.0, color: AppColors.outline),
                    AchievementSection(
                      achievements: profile.achievements,
                      onPressed: () => _openAchievements(profile),
                    ),
                  ],
                ],
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  List<Widget> _buildSections(AppLocalizations t, UserProfile profile) {
    final leagueCareer = profile.leagueCareer;
    final membership = profile.club;

    return [
      ProfileSection(
        title: t.translate(LeagueType.solo.titleKey),
        isTestData: leagueCareer.isTestData,
        child: LeagueStandingRow(
          standings: leagueCareer.standings,
          countryCode: profile.countryCode,
        ),
      ),
      ProfileSection(
        title: t.translate(LeagueType.club.titleKey),
        isTestData: membership?.isTestData ?? false,
        child: Column(
          children: [
            ClubCard(club: membership?.club),
            if (membership != null) ...[
              const SizedBox(height: cardSpacing),
              LeagueStandingRow(
                standings: membership.standings,
                countryCode: membership.countryCode,
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildError(AppLocalizations t) {
    return [
      const SizedBox(height: 40.0),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: contentPadding),
        child: Text(
          t.translate('user_profile_load_error'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16.0, height: 1.5),
        ),
      ),
      const SizedBox(height: 24.0),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: contentPadding),
        child: FilledButton(
          onPressed: _loadProfile,
          child: Text(t.translate('user_profile_retry')),
        ),
      ),
    ];
  }
}
