import '../helper_models/club_preview.dart';
import '../helper_models/league/league_scope.dart';
import '../helper_models/profile/club_membership.dart';

/// Lädt die Clubs der Benutzer.
///
/// Liefert vorerst nur Testdaten. Später kommen die Clubs aus Supabase.
class ClubRepository {
  /// Gibt `null` zurück, wenn der Benutzer in keinem Club ist.
  Future<ClubMembership?> loadMembership(String userId) async {
    return const ClubMembership(
      club: ClubPreview(id: 'test-club', name: 'Testclub'),
      leagueLevels: {LeagueScope.national: 4, LeagueScope.international: 7},
      isTestData: true,
    );
  }
}
