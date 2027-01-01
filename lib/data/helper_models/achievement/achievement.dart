import 'package:flutter/material.dart';

import '../../../core/consts/distance_consts.dart';

/// Gruppe, in der ein Achievement auf der Übersicht steht.
enum AchievementCategory {
  singleRun('achievement_category_single_run'),
  totalDistance('achievement_category_total_distance'),
  runCount('achievement_category_run_count'),
  seasonDistance('achievement_category_season_distance'),
  seasonRunCount('achievement_category_season_run_count'),
  league('achievement_category_league');

  /// Übersetzungsschlüssel der Bezeichnung.
  final String titleKey;

  const AchievementCategory(this.titleKey);
}

/// Wert, der für ein Achievement zählt.
enum AchievementMetric {
  longestRun('achievement_longest_run_description', isDistance: true),
  totalDistance('achievement_total_distance_description', isDistance: true),
  runCount('achievement_run_count_description'),
  seasonDistance('achievement_season_distance_description', isDistance: true),
  seasonRunCount('achievement_season_run_count_description'),
  promotionCount('achievement_promotion_description'),
  seasonWinCount('achievement_season_win_description'),

  /// 1, sobald die 1. Liga erreicht ist.
  topLeague('achievement_top_league_description'),

  /// 1, sobald der Benutzer in einem Club ist.
  clubMembership('achievement_club_description');

  /// Übersetzungsschlüssel der Beschreibung.
  final String descriptionKey;

  /// Ob der Wert eine Strecke in Metern ist, sonst eine Anzahl.
  final bool isDistance;

  const AchievementMetric(this.descriptionKey, {this.isDistance = false});
}

/// Alle Achievements, die ein Benutzer erreichen kann.
///
/// Innerhalb einer Kategorie vom leichtesten zum schwersten.
enum Achievement {
  fiveKilometers(
    category: AchievementCategory.singleRun,
    metric: AchievementMetric.longestRun,
    target: 5000.0,
    titleKey: 'race_distance_5k',
    icon: Icons.directions_run_rounded,
  ),
  tenKilometers(
    category: AchievementCategory.singleRun,
    metric: AchievementMetric.longestRun,
    target: 10000.0,
    titleKey: 'race_distance_10k',
    icon: Icons.bolt_rounded,
  ),
  halfMarathon(
    category: AchievementCategory.singleRun,
    metric: AchievementMetric.longestRun,
    target: halfMarathonInMeters,
    titleKey: 'race_distance_half_marathon',
    icon: Icons.military_tech_rounded,
  ),
  marathon(
    category: AchievementCategory.singleRun,
    metric: AchievementMetric.longestRun,
    target: marathonInMeters,
    titleKey: 'race_distance_marathon',
    icon: Icons.workspace_premium_rounded,
  ),
  totalDistance100(
    category: AchievementCategory.totalDistance,
    metric: AchievementMetric.totalDistance,
    target: 100000.0,
    titleKey: 'achievement_total_distance_100',
    icon: Icons.route_rounded,
  ),
  totalDistance500(
    category: AchievementCategory.totalDistance,
    metric: AchievementMetric.totalDistance,
    target: 500000.0,
    titleKey: 'achievement_total_distance_500',
    icon: Icons.map_rounded,
  ),
  totalDistance1000(
    category: AchievementCategory.totalDistance,
    metric: AchievementMetric.totalDistance,
    target: 1000000.0,
    titleKey: 'achievement_total_distance_1000',
    icon: Icons.terrain_rounded,
  ),
  totalDistance5000(
    category: AchievementCategory.totalDistance,
    metric: AchievementMetric.totalDistance,
    target: 5000000.0,
    titleKey: 'achievement_total_distance_5000',
    icon: Icons.rocket_launch_rounded,
  ),
  firstRun(
    category: AchievementCategory.runCount,
    metric: AchievementMetric.runCount,
    target: 1.0,
    titleKey: 'achievement_first_run',
    icon: Icons.flag_rounded,
  ),
  runCount10(
    category: AchievementCategory.runCount,
    metric: AchievementMetric.runCount,
    target: 10.0,
    titleKey: 'achievement_run_count_10',
    icon: Icons.repeat_rounded,
  ),
  runCount50(
    category: AchievementCategory.runCount,
    metric: AchievementMetric.runCount,
    target: 50.0,
    titleKey: 'achievement_run_count_50',
    icon: Icons.favorite_rounded,
  ),
  runCount100(
    category: AchievementCategory.runCount,
    metric: AchievementMetric.runCount,
    target: 100.0,
    titleKey: 'achievement_run_count_100',
    icon: Icons.stars_rounded,
  ),
  runCount500(
    category: AchievementCategory.runCount,
    metric: AchievementMetric.runCount,
    target: 500.0,
    titleKey: 'achievement_run_count_500',
    icon: Icons.all_inclusive_rounded,
  ),
  seasonDistance50(
    category: AchievementCategory.seasonDistance,
    metric: AchievementMetric.seasonDistance,
    target: 50000.0,
    titleKey: 'achievement_season_distance_50',
    icon: Icons.calendar_month_rounded,
  ),
  seasonDistance100(
    category: AchievementCategory.seasonDistance,
    metric: AchievementMetric.seasonDistance,
    target: 100000.0,
    titleKey: 'achievement_season_distance_100',
    icon: Icons.event_available_rounded,
  ),
  seasonDistance150(
    category: AchievementCategory.seasonDistance,
    metric: AchievementMetric.seasonDistance,
    target: 150000.0,
    titleKey: 'achievement_season_distance_150',
    icon: Icons.auto_awesome_rounded,
  ),
  seasonDistance200(
    category: AchievementCategory.seasonDistance,
    metric: AchievementMetric.seasonDistance,
    target: 200000.0,
    titleKey: 'achievement_season_distance_200',
    icon: Icons.local_fire_department_rounded,
  ),
  seasonDistance250(
    category: AchievementCategory.seasonDistance,
    metric: AchievementMetric.seasonDistance,
    target: 250000.0,
    titleKey: 'achievement_season_distance_250',
    icon: Icons.diamond_rounded,
  ),
  seasonRunCount5(
    category: AchievementCategory.seasonRunCount,
    metric: AchievementMetric.seasonRunCount,
    target: 5.0,
    titleKey: 'achievement_season_run_count_5',
    icon: Icons.music_note_rounded,
  ),
  seasonRunCount10(
    category: AchievementCategory.seasonRunCount,
    metric: AchievementMetric.seasonRunCount,
    target: 10.0,
    titleKey: 'achievement_season_run_count_10',
    icon: Icons.timer_rounded,
  ),
  seasonRunCount15(
    category: AchievementCategory.seasonRunCount,
    metric: AchievementMetric.seasonRunCount,
    target: 15.0,
    titleKey: 'achievement_season_run_count_15',
    icon: Icons.double_arrow_rounded,
  ),
  seasonRunCount20(
    category: AchievementCategory.seasonRunCount,
    metric: AchievementMetric.seasonRunCount,
    target: 20.0,
    titleKey: 'achievement_season_run_count_20',
    icon: Icons.whatshot_rounded,
  ),
  clubMember(
    category: AchievementCategory.league,
    metric: AchievementMetric.clubMembership,
    target: 1.0,
    titleKey: 'achievement_club_member',
    icon: Icons.groups_rounded,
  ),
  firstPromotion(
    category: AchievementCategory.league,
    metric: AchievementMetric.promotionCount,
    target: 1.0,
    titleKey: 'achievement_first_promotion',
    icon: Icons.trending_up_rounded,
  ),
  seasonWin(
    category: AchievementCategory.league,
    metric: AchievementMetric.seasonWinCount,
    target: 1.0,
    titleKey: 'achievement_season_win',
    icon: Icons.emoji_events_rounded,
  ),
  topLeague(
    category: AchievementCategory.league,
    metric: AchievementMetric.topLeague,
    target: 1.0,
    titleKey: 'achievement_top_league',
    icon: Icons.looks_one_rounded,
  );

  final AchievementCategory category;
  final AchievementMetric metric;

  /// Ab diesem Wert ist das Achievement erreicht.
  final double target;

  /// Übersetzungsschlüssel der Bezeichnung.
  final String titleKey;
  final IconData icon;

  const Achievement({
    required this.category,
    required this.metric,
    required this.target,
    required this.titleKey,
    required this.icon,
  });

  /// Übersetzungsschlüssel der Beschreibung.
  String get descriptionKey => this == Achievement.firstRun
      ? 'achievement_first_run_description'
      : metric.descriptionKey;
}
