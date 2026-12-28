import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/user_profile/user_profile_bloc.dart';
import '../../../../blocs/user_profile/user_profile_event.dart';
import '../../../../blocs/user_profile/user_profile_state.dart';
import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../data/helper_models/league/league_scope.dart';
import '../../../../data/helper_models/profile/user_profile.dart';
import '../../../../data/helper_models/user_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/cards/club_card.dart';
import '../widgets/cards/league_standing_card.dart';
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
        // Der Farbverlauf scheint hinter der Leiste durch.
        backgroundColor: Colors.transparent,
      ),
      body: Stack(
        children: [
          const AccentGlowBackground(),
          SafeArea(
            bottom: false,
            child: BlocBuilder<UserProfileBloc, UserProfileState>(
              builder: (context, state) => switch (state) {
                UserProfileLoaded(:final profile) => ProfileTabs(
                  profile: profile,
                  header: _buildHeader(
                    registeredAt: profile.registeredAt,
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

  /// Name und Avatar sind schon zu sehen, während das Profil noch lädt.
  Widget _buildHeader({
    DateTime? registeredAt,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ProfileHeader(name: widget.user.name, registeredAt: registeredAt),
          ...children,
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
        child: ClubCard(membership: profile.club),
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
