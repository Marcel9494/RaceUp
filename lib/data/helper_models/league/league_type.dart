import '../../../core/consts/league_consts.dart';

/// Art einer Liga. In einer Clubliga treten Laufclubs statt einzelner Benutzer
/// gegeneinander an.
enum LeagueType {
  solo(
    size: soloLeagueSize,
    promotionCount: soloPromotionCount,
    relegationCount: soloRelegationCount,
    titleKey: 'league_type_solo',
  ),
  club(
    size: clubLeagueSize,
    promotionCount: clubPromotionCount,
    relegationCount: clubRelegationCount,
    titleKey: 'league_type_club',
  );

  /// So viele Teilnehmer hat eine volle Liga.
  final int size;

  /// So viele der besten Teilnehmer steigen am Ende einer Saison auf.
  final int promotionCount;

  /// So viele der schlechtesten Teilnehmer steigen am Ende einer Saison ab.
  final int relegationCount;

  /// Übersetzungsschlüssel der Bezeichnung.
  final String titleKey;

  const LeagueType({
    required this.size,
    required this.promotionCount,
    required this.relegationCount,
    required this.titleKey,
  });
}
