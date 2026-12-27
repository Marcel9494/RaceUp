import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../models/user.dart';

/// Lädt und bearbeitet die Profile der Benutzer.
///
/// Neue Profile legt ein Trigger in der Datenbank bei der Registrierung an.
class UserRepository {
  static const String _table = 'users';

  SupabaseClient get _client => Supabase.instance.client;

  Future<User> loadUser(String userId) async {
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
