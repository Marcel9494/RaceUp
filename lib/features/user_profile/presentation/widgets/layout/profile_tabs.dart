import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/statistics/activity_statistics.dart';
import '../../../../../data/helper_models/profile/user_profile.dart';
import '../../../../../l10n/app_localizations.dart';
import '../cards/league_history.dart';
import '../cards/profile_run_card.dart';
import '../cards/race_count_card.dart';
import '../cards/statistics_grid.dart';
import '../charts/season_chart_card.dart';
import 'profile_tab_list.dart';

enum _ProfileTab {
  statistics('user_profile_statistics_tab'),
  history('user_profile_history_tab'),
  runs('user_profile_runs_tab');

  /// Übersetzungsschlüssel der Beschriftung.
  final String titleKey;

  const _ProfileTab(this.titleKey);
}

/// Tabs der Profilseite, zwischen denen der Benutzer auch wischen kann.
///
/// Der [header] scrollt nach oben weg, die Leiste mit den Tabs bleibt stehen.
class ProfileTabs extends StatelessWidget {
  static const double _tabBarHeight = 48.0;

  final ScrollController scrollController;
  final UserProfile profile;
  final Widget header;

  const ProfileTabs({
    super.key,
    required this.scrollController,
    required this.profile,
    required this.header,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return DefaultTabController(
      length: _ProfileTab.values.length,
      child: NestedScrollView(
        controller: scrollController,
        headerSliverBuilder: (context, isInnerScrolled) => [
          SliverToBoxAdapter(child: header),
          // Sorgt dafür, dass der Inhalt erst unter der Leiste beginnt.
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: PinnedHeaderSliver(
              child: SizedBox(
                height: _tabBarHeight,
                child: TabBar(
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  labelStyle: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                  ),
                  dividerColor: AppColors.outline,
                  tabs: [
                    for (final tab in _ProfileTab.values)
                      Tab(text: t.translate(tab.titleKey)),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: Padding(
          padding: const EdgeInsets.only(top: _tabBarHeight),
          child: TabBarView(
            children: [for (final tab in _ProfileTab.values) _buildTab(t, tab)],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(AppLocalizations t, _ProfileTab tab) {
    // Über den Schlüssel merkt sich jeder Tab, wie weit er gescrollt ist.
    final key = PageStorageKey(tab);

    return switch (tab) {
      _ProfileTab.statistics => ProfileTabList.single(
        key: key,
        isTestData: profile.hasTestStatistics,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: cardSpacing,
          children: [
            StatisticsGrid(
              statistics: profile.statistics,
              bestSeason: findBestSeason(profile.seasons),
            ),
            SeasonChartCard(seasons: profile.seasons, runs: profile.runs),
            RaceCountCard(raceCounts: profile.statistics.raceCounts),
          ],
        ),
      ),
      _ProfileTab.history => ProfileTabList.single(
        key: key,
        isTestData: profile.leagueCareer.isTestData,
        child: LeagueHistory(
          standings: profile.leagueCareer.standings,
          histories: profile.leagueCareer.histories,
          currentSeason: profile.currentSeason,
          countryCode: profile.countryCode,
        ),
      ),
      _ProfileTab.runs when profile.runs.isEmpty => ProfileTabList.single(
        key: key,
        isTestData: profile.hasTestStatistics,
        child: Text(
          t.translate('user_profile_no_runs'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.mutedText),
        ),
      ),
      _ProfileTab.runs => ProfileTabList(
        key: key,
        isTestData: profile.hasTestStatistics,
        itemCount: profile.runs.length,
        itemBuilder: (context, index) {
          final run = profile.runs[index];
          return ProfileRunCard(key: ValueKey(run.id), run: run);
        },
      ),
    };
  }
}
