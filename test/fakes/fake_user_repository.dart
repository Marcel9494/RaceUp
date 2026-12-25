import 'package:race_up/data/models/user.dart';
import 'package:race_up/data/repositories/user_repository.dart';

/// Hält das Profil eines Läufers im Speicher statt in Supabase.
class FakeUserRepository implements UserRepository {
  bool hasTrackingHintSeen = false;
  String? locale;

  @override
  Future<User> loadUser(String userId) async {
    return User(
      id: userId,
      firstName: 'Lena',
      locale: locale,
      hasTrackingHintSeen: hasTrackingHintSeen,
      createdAt: DateTime.utc(2026, 12, 24),
    );
  }

  @override
  Future<void> updateLocale(String userId, String locale) async {
    this.locale = locale;
  }

  @override
  Future<void> markTrackingHintSeen(String userId) async {
    hasTrackingHintSeen = true;
  }
}
