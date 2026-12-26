import 'package:shared_preferences/shared_preferences.dart';

import '../helper_models/onboarding_status.dart';

/// Lädt und speichert den Onboarding-Status lokal auf dem Gerät.
///
/// Das Onboarding wird vor der Registrierung angezeigt. Zu diesem Zeitpunkt
/// gibt es noch kein Benutzerkonto, daher liegt der Status nicht in Supabase.
class OnboardingRepository {
  static const String completedKey = 'onboarding_completed';

  Future<OnboardingStatus> loadOnboardingStatus() async {
    final preferences = await SharedPreferences.getInstance();
    return OnboardingStatus(
      isCompleted: preferences.getBool(completedKey) ?? false,
    );
  }

  Future<void> saveOnboardingStatus(OnboardingStatus onboardingStatus) async {
    final preferences = await SharedPreferences.getInstance();
    final isSaved = await preferences.setBool(
      completedKey,
      onboardingStatus.isCompleted,
    );
    if (!isSaved) {
      throw Exception('Onboarding-Status konnte nicht gespeichert werden.');
    }
  }
}
