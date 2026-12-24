import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/data/repositories/onboarding_repository.dart';
import 'package:race_up/features/auth/presentation/pages/register_page.dart';
import 'package:race_up/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:race_up/l10n/app_localizations.dart';
import 'package:race_up/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final t = AppLocalizations(const Locale('de'));

  /// Die Onboarding-Animationen laufen in Dauerschleife, daher würde
  /// `pumpAndSettle` nie fertig werden.
  Future<void> pumpTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, Object> storedValues = const {},
  }) async {
    SharedPreferences.setMockInitialValues(storedValues);
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      RepositoryProvider(
        create: (context) => OnboardingRepository(),
        child: const RaceUpApp(),
      ),
    );
    await pumpTransition(tester);
  }

  Future<bool?> loadStoredValue() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(OnboardingRepository.completedKey);
  }

  testWidgets('führt durch alle Seiten bis zur Registrierung', (tester) async {
    await pumpApp(tester);
    expect(find.text(t.translate('onboarding_run_title')), findsOneWidget);

    for (final title in [
      t.translate('onboarding_league_title'),
      t.translate('onboarding_league_system_title'),
      t.translate('onboarding_club_title'),
      t.translate('onboarding_map_title'),
    ]) {
      await tester.tap(find.text(t.translate('onboarding_next')));
      await pumpTransition(tester);
      expect(find.text(title), findsOneWidget);
    }

    await tester.tap(find.text(t.translate('onboarding_start')));
    await pumpTransition(tester);

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
    expect(await loadStoredValue(), isTrue);
  });

  testWidgets('kann übersprungen werden', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text(t.translate('onboarding_skip')));
    await pumpTransition(tester);

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(await loadStoredValue(), isTrue);
  });

  testWidgets('erscheint nach dem Abschluss nicht noch einmal', (tester) async {
    await pumpApp(
      tester,
      storedValues: {OnboardingRepository.completedKey: true},
    );

    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
  });
}
