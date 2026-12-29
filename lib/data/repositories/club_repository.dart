import '../helper_models/club_preview.dart';
import '../helper_models/league/league_scope.dart';
import '../helper_models/league/league_standing.dart';
import '../helper_models/league/league_type.dart';
import '../helper_models/profile/club_membership.dart';

/// Lädt die Clubs der Benutzer.
///
/// Liefert vorerst nur Testdaten. Später kommen die Clubs aus Supabase.
class ClubRepository {
  /// Gibt `null` zurück, wenn der Benutzer in keinem Club ist.
  Future<ClubMembership?> loadMembership(String userId) async {
    return ClubMembership(
      club: const ClubPreview(id: 'test-club', name: 'Testclub'),
      countryCode: 'DE',
      standings: {
        LeagueScope.national: LeagueStanding(
          type: LeagueType.club,
          level: 4,
          rank: 2,
          memberCount: LeagueType.club.size,
        ),
        LeagueScope.international: LeagueStanding(
          type: LeagueType.club,
          level: 7,
          rank: 9,
          memberCount: LeagueType.club.size,
        ),
      },
      isTestData: true,
    );
  }
}
