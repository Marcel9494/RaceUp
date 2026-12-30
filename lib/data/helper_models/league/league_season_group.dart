import 'package:equatable/equatable.dart';

import 'league_season.dart';

/// Aufeinanderfolgende Saisons in derselben Liga.
class LeagueSeasonGroup extends Equatable {
  /// Die neueste zuerst, nie leer.
  final List<LeagueSeason> seasons;

  const LeagueSeasonGroup({required this.seasons});

  int get level => seasons.first.level;

  /// Wie die letzte Saison in dieser Liga ausging. `null`, solange sie noch
  /// läuft.
  LeagueResult? get result => seasons.first.result;

  /// Liga danach oder `null`, wenn der Benutzer weder auf- noch abgestiegen
  /// ist.
  int? get nextLevel => switch (result) {
    LeagueResult.promoted => level - 1,
    LeagueResult.stayed || null => null,
    LeagueResult.relegated => level + 1,
  };

  @override
  List<Object?> get props => [seasons];
}
