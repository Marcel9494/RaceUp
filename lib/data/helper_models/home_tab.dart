import 'package:flutter/material.dart';

/// Bereiche der Startseite, von links nach rechts in der unteren Leiste.
enum HomeTab {
  leagues(titleKey: 'league_title', icon: Icons.leaderboard_rounded),
  worldMap(titleKey: 'world_map_title', icon: Icons.public_rounded),
  club(titleKey: 'club_title', icon: Icons.groups_rounded);

  /// Übersetzungsschlüssel des Titels.
  final String titleKey;
  final IconData icon;

  const HomeTab({required this.titleKey, required this.icon});
}
