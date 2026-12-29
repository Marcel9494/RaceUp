import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../../core/consts/test_data_consts.dart';
import '../models/user.dart';

/// Lädt und bearbeitet die Profile der Benutzer.
///
/// Neue Profile legt ein Trigger in der Datenbank bei der Registrierung an.
class UserRepository {
  static const String _table = 'users';

  static final User _testUser = User(
    id: testUserId,
    name: testUserName,
    locale: 'de_DE',
    hasTrackingHintSeen: true,
    createdAt: DateTime.utc(2026, 3, 14),
  );

  SupabaseClient get _client => Supabase.instance.client;

  Future<User> loadUser(String userId) async {
    if (userId == testUserId) {
      return _testUser;
    }
    final json = await _client.from(_table).select().eq('id', userId).single();
    return User.fromJson(json);
  }

  Future<void> updateLocale(String userId, String locale) async {
    await _client.from(_table).update({'locale': locale}).eq('id', userId);
  }

  Future<void> markTrackingHintSeen(String userId) async {
    await _client
        .from(_table)
        .update({'has_tracking_hint_seen': true})
        .eq('id', userId);
  }
}
