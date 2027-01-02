import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/formatters/date_formatter.dart';
import 'package:race_up/core/utils/league/season_calculator.dart';
import 'package:race_up/data/helper_models/auth_account.dart';
import 'package:race_up/data/helper_models/auth_session.dart';
import 'package:race_up/data/helper_models/exceptions/auth_request_exception.dart';
import 'package:race_up/data/helper_models/geo_position.dart';
import 'package:race_up/data/helper_models/profile/activity_history.dart';
import 'package:race_up/data/helper_models/profile/activity_summary.dart';
import 'package:race_up/data/helper_models/sport.dart';
import 'package:race_up/data/helper_models/user_preview.dart';
import 'package:race_up/data/models/activity.dart';
import 'package:race_up/data/repositories/activity_repository.dart';
import 'package:race_up/data/repositories/app_info_repository.dart';
import 'package:race_up/data/repositories/auth_repository.dart';
import 'package:race_up/data/repositories/club_repository.dart';
import 'package:race_up/data/repositories/feedback_repository.dart';
import 'package:race_up/data/repositories/league_repository.dart';
import 'package:race_up/data/repositories/onboarding_repository.dart';
import 'package:race_up/data/repositories/settings_repository.dart';
import 'package:race_up/data/repositories/user_repository.dart';
import 'package:race_up/features/achievement/presentation/pages/achievements_page.dart';
import 'package:race_up/features/activity/presentation/pages/activity_page.dart';
import 'package:race_up/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:race_up/features/auth/presentation/pages/login_page.dart';
import 'package:race_up/features/auth/presentation/pages/register_page.dart';
import 'package:race_up/features/auth/presentation/pages/reset_password_page.dart';
import 'package:race_up/features/auth/presentation/pages/tracking_hint_page.dart';
import 'package:race_up/features/club/presentation/pages/club_detail_page.dart';
import 'package:race_up/features/club/presentation/pages/club_page.dart';
import 'package:race_up/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:race_up/features/home/presentation/widgets/home_drawer.dart';
import 'package:race_up/features/league/presentation/pages/league_detail_page.dart';
import 'package:race_up/features/league/presentation/pages/league_ranking_page.dart';
import 'package:race_up/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:race_up/features/settings/presentation/pages/about_page.dart';
import 'package:race_up/features/settings/presentation/pages/change_email_page.dart';
import 'package:race_up/features/settings/presentation/pages/feedback_page.dart';
import 'package:race_up/features/settings/presentation/pages/settings_page.dart';
import 'package:race_up/features/user_profile/presentation/pages/user_profile_page.dart';
import 'package:race_up/features/user_profile/presentation/widgets/cards/achievement_row.dart';
import 'package:race_up/features/user_profile/presentation/widgets/cards/club_card.dart';
import 'package:race_up/features/user_profile/presentation/widgets/cards/league_history.dart';
import 'package:race_up/features/user_profile/presentation/widgets/cards/league_standing_card.dart';
import 'package:race_up/features/user_profile/presentation/widgets/cards/profile_run_card.dart';
import 'package:race_up/features/user_profile/presentation/widgets/cards/statistics_grid.dart';
import 'package:race_up/features/user_profile/presentation/widgets/charts/activity_calendar.dart';
import 'package:race_up/features/user_profile/presentation/widgets/charts/activity_heatmap.dart';
import 'package:race_up/features/user_profile/presentation/widgets/charts/chart_period_selector.dart';
import 'package:race_up/features/user_profile/presentation/widgets/charts/season_chart_card.dart';
import 'package:race_up/features/user_profile/presentation/widgets/layout/profile_header.dart';
import 'package:race_up/features/world_map/presentation/pages/world_map_page.dart';
import 'package:race_up/l10n/app_localizations.dart';
import 'package:race_up/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes/fake_activity_repository.dart';
import 'fakes/fake_app_info_repository.dart';
import 'fakes/fake_auth_repository.dart';
import 'fakes/fake_feedback_repository.dart';
import 'fakes/fake_user_repository.dart';

void main() {
  final t = AppLocalizations(const Locale('de'));

  late FakeAuthRepository authRepository;
  late FakeUserRepository userRepository;
  late FakeActivityRepository activityRepository;
  late FakeFeedbackRepository feedbackRepository;

  setUp(() {
    authRepository = FakeAuthRepository();
    userRepository = FakeUserRepository();
    activityRepository = FakeActivityRepository();
    feedbackRepository = FakeFeedbackRepository();
  });

  /// Die Onboarding-Animationen laufen in Dauerschleife, daher würde
  /// `pumpAndSettle` nie fertig werden.
  Future<void> pumpTransition(WidgetTester tester) async {
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    bool isOnboardingCompleted = true,
  }) async {
    // Hoher Bildschirm, damit alle Buttons ohne Scrollen erreichbar sind.
    tester.view.physicalSize = const Size(420.0, 1700.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    SharedPreferences.setMockInitialValues({
      if (isOnboardingCompleted) OnboardingRepository.completedKey: true,
    });

    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider(create: (context) => OnboardingRepository()),
          RepositoryProvider(create: (context) => SettingsRepository()),
          RepositoryProvider<AuthRepository>(
            create: (context) => authRepository,
          ),
          RepositoryProvider<UserRepository>(
            create: (context) => userRepository,
          ),
          RepositoryProvider<ActivityRepository>(
            create: (context) => activityRepository,
          ),
          RepositoryProvider(create: (context) => LeagueRepository()),
          RepositoryProvider(create: (context) => ClubRepository()),
          RepositoryProvider<AppInfoRepository>(
            create: (context) => FakeAppInfoRepository(),
          ),
          RepositoryProvider<FeedbackRepository>(
            create: (context) => feedbackRepository,
          ),
        ],
        child: const RaceUpApp(),
      ),
    );
    await pumpTransition(tester);
  }

  /// Startet die App mit einem angemeldeten Benutzer.
  Future<void> pumpHomePage(WidgetTester tester) async {
    authRepository.currentUserId = FakeAuthRepository.userId;
    userRepository.hasTrackingHintSeen = true;
    await pumpApp(tester);
  }

  Future<void> tapText(WidgetTester tester, String key) async {
    await tester.tap(find.text(t.translate(key)));
    await pumpTransition(tester);
  }

  Future<void> enterText(WidgetTester tester, String key, String text) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, t.translate(key)),
      text,
    );
    await tester.pump();
  }

  /// Tippt auf einen Eintrag in der unteren Leiste oder in der Sidebar.
  Future<void> tapEntry(WidgetTester tester, Type menu, String key) async {
    await tester.tap(
      find.descendant(
        of: find.byType(menu),
        matching: find.text(t.translate(key)),
      ),
    );
    await pumpTransition(tester);
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.byType(DrawerButton));
    await pumpTransition(tester);
  }

  Future<bool?> loadStoredValue() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(OnboardingRepository.completedKey);
  }

  group('Onboarding', () {
    testWidgets('führt durch alle Seiten bis zur Registrierung', (
      tester,
    ) async {
      await pumpApp(tester, isOnboardingCompleted: false);
      expect(find.text(t.translate('onboarding_run_title')), findsOneWidget);

      for (final titleKey in [
        'onboarding_league_title',
        'onboarding_league_system_title',
        'onboarding_club_title',
        'onboarding_map_title',
      ]) {
        await tapText(tester, 'onboarding_next');
        expect(find.text(t.translate(titleKey)), findsOneWidget);
      }
      await tapText(tester, 'onboarding_start');

      expect(find.byType(RegisterPage), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
      expect(await loadStoredValue(), isTrue);
    });

    testWidgets('kann übersprungen werden', (tester) async {
      await pumpApp(tester, isOnboardingCompleted: false);
      await tapText(tester, 'onboarding_skip');

      expect(find.byType(RegisterPage), findsOneWidget);
      expect(await loadStoredValue(), isTrue);
    });

    testWidgets('erscheint nach dem Abschluss nicht noch einmal', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(RegisterPage), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
    });
  });

  group('Authentifizierung', () {
    testWidgets('führt von der Registrierung zur Weltkarte', (tester) async {
      await pumpApp(tester);
      await enterText(tester, 'auth_name', 'Lena');
      await enterText(tester, 'auth_email', 'lena@example.com');
      await enterText(tester, 'auth_password', 'geheim123');
      await tapText(tester, 'auth_register_button');
      expect(find.byType(TrackingHintPage), findsOneWidget);

      await tapText(tester, 'auth_tracking_hint_button');
      expect(find.byType(WorldMapPage), findsOneWidget);
      expect(userRepository.hasTrackingHintSeen, isTrue);
    });

    testWidgets('prüft die Eingaben vor der Registrierung', (tester) async {
      await pumpApp(tester);
      await enterText(tester, 'auth_email', 'keine-adresse');
      await enterText(tester, 'auth_password', '123');
      await tapText(tester, 'auth_register_button');

      for (final errorKey in [
        'auth_empty_name_error',
        'auth_invalid_email_error',
        'auth_short_password_error',
      ]) {
        expect(find.text(t.translate(errorKey)), findsOneWidget);
      }
      expect(find.byType(RegisterPage), findsOneWidget);
    });

    testWidgets('lässt Gäste ohne Eingaben weiter', (tester) async {
      await pumpApp(tester);
      await tapText(tester, 'auth_continue_as_guest');

      expect(find.byType(TrackingHintPage), findsOneWidget);
    });

    testWidgets('zeigt falsche Anmeldedaten an und meldet danach an', (
      tester,
    ) async {
      userRepository.hasTrackingHintSeen = true;
      await pumpApp(tester);
      await tapText(tester, 'auth_go_to_login');
      expect(find.byType(LoginPage), findsOneWidget);

      await enterText(tester, 'auth_email', 'lena@example.com');
      await enterText(tester, 'auth_password', 'geheim123');
      authRepository.nextError = AuthErrorType.invalidCredentials;
      await tapText(tester, 'auth_login_button');
      expect(
        find.text(t.translate('auth_invalid_credentials_error')),
        findsOneWidget,
      );

      await tapText(tester, 'auth_login_button');
      expect(find.byType(LoginPage), findsNothing);
      expect(find.byType(WorldMapPage), findsOneWidget);
    });

    testWidgets('übernimmt die E-Mail beim Zurücksetzen des Passworts', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapText(tester, 'auth_go_to_login');
      await enterText(tester, 'auth_email', 'lena@example.com');
      await tapText(tester, 'auth_forgot_password');
      expect(find.byType(ForgotPasswordPage), findsOneWidget);
      expect(find.text('lena@example.com'), findsOneWidget);

      await tapText(tester, 'auth_send_link');
      expect(
        find.text(t.translate('auth_reset_email_sent_title')),
        findsOneWidget,
      );
    });

    testWidgets('legt über den Link ein neues Passwort fest', (tester) async {
      userRepository.hasTrackingHintSeen = true;
      await pumpApp(tester);
      authRepository.addSession(AuthSessionStatus.passwordRecovery);
      await pumpTransition(tester);
      expect(find.byType(ResetPasswordPage), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'neuesPasswort');
      await tester.enterText(fields.last, 'anderesPasswort');
      await tapText(tester, 'auth_save_password');
      expect(
        find.text(t.translate('auth_passwords_do_not_match_error')),
        findsOneWidget,
      );

      await tester.enterText(fields.last, 'neuesPasswort');
      await tapText(tester, 'auth_save_password');
      expect(find.byType(WorldMapPage), findsOneWidget);
    });
  });

  group('Startseite', () {
    testWidgets('beginnt mit der Karte und wechselt über die untere Leiste', (
      tester,
    ) async {
      await pumpHomePage(tester);
      expect(find.byType(WorldMapPage), findsOneWidget);
      expect(find.byType(LeagueRankingPage), findsNothing);

      await tapEntry(tester, HomeBottomBar, 'league_title');
      expect(find.byType(LeagueRankingPage), findsOneWidget);
      expect(find.byType(WorldMapPage), findsNothing);

      await tapEntry(tester, HomeBottomBar, 'club_title');
      expect(find.byType(ClubPage), findsOneWidget);

      await tapEntry(tester, HomeBottomBar, 'world_map_title');
      expect(find.byType(WorldMapPage), findsOneWidget);
    });

    testWidgets('wechselt über die Sidebar und schließt sie danach', (
      tester,
    ) async {
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'club_title');

      expect(find.byType(HomeDrawer), findsNothing);
      expect(find.byType(ClubPage), findsOneWidget);
    });

    testWidgets('öffnet das eigene Profil über die Sidebar', (tester) async {
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');

      expect(find.byType(UserProfilePage), findsOneWidget);
      // Der Name steht in der Leiste.
      expect(find.widgetWithText(AppBar, 'Lena'), findsOneWidget);
      expect(find.text('Registriert seit 24. Dezember 2026'), findsOneWidget);
    });

    testWidgets('wechselt im Profil per Wischen und Antippen den Tab', (
      tester,
    ) async {
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');
      // Der Verlauf steht mit im Tab der Statistik.
      expect(find.byType(StatisticsGrid), findsOneWidget);
      expect(find.byType(SeasonChartCard), findsOneWidget);

      await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1000);
      await pumpTransition(tester);
      expect(find.byType(StatisticsGrid), findsNothing);
      expect(find.byType(LeagueHistory), findsOneWidget);
      expect(
        find.text(t.translate('league_current_season')),
        findsOneWidget,
      );
      // Auf- und Abstiege stehen zwischen den Ligen.
      expect(find.text('Aufstieg in die 3. Liga'), findsOneWidget);
      expect(find.text('Aufstieg in die 4. Liga'), findsOneWidget);
      expect(find.text('Abstieg in die 5. Liga'), findsOneWidget);
      expect(find.text('96,4 km'), findsOneWidget);
      expect(find.text('13 Läufe'), findsOneWidget);

      await tester.tap(
        find.widgetWithText(Tab, t.translate('user_profile_runs_tab')),
      );
      await pumpTransition(tester);
      expect(find.text(t.translate('user_profile_no_runs')), findsOneWidget);
    });

    testWidgets('zeigt im Profil die Werte der aktuellen Saison', (
      tester,
    ) async {
      activityRepository.activityHistory = ActivityHistory(
        activities: [
          ActivitySummary(
            id: 'activity-1',
            startedAt: DateTime.now(),
            duration: const Duration(minutes: 50),
            distanceInMeters: 8240.0,
          ),
        ],
      );
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');

      Finder inHeader(String text) => find.descendant(
        of: find.byType(ProfileHeader),
        matching: find.text(text),
      );
      expect(inHeader('8,2 km'), findsOneWidget);
      expect(inHeader('1'), findsOneWidget);
    });

    testWidgets('zeigt im Verlauf einen ausgewählten Monat', (tester) async {
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');

      final season = seasonStartOf(DateTime.now());
      const locale = Locale('de');
      Finder inSelector(String text) => find.descendant(
        of: find.byType(ChartPeriodSelector),
        matching: find.text(text),
      );
      await tester.ensureVisible(find.byType(ChartPeriodSelector));
      await tester.pump();
      await tester.tap(inSelector('${season.year}'));
      await pumpTransition(tester);
      expect(
        find.text(t.translate('user_profile_whole_year')),
        findsOneWidget,
      );

      await tester.tap(find.text(formatShortMonth(season, locale)));
      await pumpTransition(tester);
      expect(inSelector(formatMonth(season, locale)), findsOneWidget);
      expect(find.text(t.translate('user_profile_chart_day')), findsOneWidget);
    });

    testWidgets('zeigt den Verlauf als Raster', (tester) async {
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');

      final gridButton = find.byTooltip(t.translate('user_profile_view_grid'));
      await tester.ensureVisible(gridButton);
      await tester.pump();
      await tester.tap(gridButton);
      await pumpTransition(tester);
      // Ein Raster je Halbjahr.
      expect(find.byType(ActivityHeatmap), findsNWidgets(2));

      final season = seasonStartOf(DateTime.now());
      final selector = find.byType(ChartPeriodSelector);
      await tester.ensureVisible(selector);
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: selector,
          matching: find.text('${season.year}'),
        ),
      );
      await pumpTransition(tester);
      await tester.tap(
        find.text(formatShortMonth(season, const Locale('de'))),
      );
      await pumpTransition(tester);
      expect(find.byType(ActivityCalendar), findsOneWidget);
    });

    testWidgets('führt vom Profil zu allen Achievements', (tester) async {
      activityRepository.activityHistory = ActivityHistory(
        activities: [
          ActivitySummary(
            id: 'activity-1',
            startedAt: DateTime.utc(2026, 12, 27, 10),
            duration: const Duration(minutes: 40),
            distanceInMeters: 7650.0,
          ),
        ],
      );
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');

      Finder inRow(String key) => find.descendant(
        of: find.byType(AchievementRow),
        matching: find.text(t.translate(key)),
      );
      expect(inRow('achievement_first_run'), findsOneWidget);
      expect(inRow('achievement_total_distance_100'), findsNothing);
      // Die Achievements stehen über der Sololiga.
      expect(
        tester.getTopLeft(find.byType(AchievementRow)).dy,
        lessThan(tester.getTopLeft(find.byType(LeagueStandingCard).first).dy),
      );

      await tester.tap(find.byTooltip(t.translate('achievement_title')));
      await pumpTransition(tester);
      expect(find.byType(AchievementsPage), findsOneWidget);
      expect(find.text('Laufe 10 km in einem einzigen Lauf.'), findsOneWidget);
      expect(find.text('7,6 / 10 km'), findsOneWidget);
    });

    testWidgets('führt im Profil zum Club und zu den Ligen', (tester) async {
      userRepository.locale = 'de_AT';
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');

      await tester.tap(find.byType(ClubCard));
      await pumpTransition(tester);
      expect(find.byType(ClubDetailPage), findsOneWidget);
      expect(find.text('Testclub'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await pumpTransition(tester);
      // Fehlende Kilometer und Vorsprung.
      expect(find.text('Noch 26,8 km'), findsOneWidget);
      expect(find.text('Noch 16,3 km'), findsOneWidget);
      expect(find.text('+36,4 km'), findsOneWidget);

      // Die Sololiga steht über der Clubliga.
      expect(find.byType(LeagueStandingCard), findsNWidgets(4));
      await tester.tap(find.byType(LeagueStandingCard).first);
      await pumpTransition(tester);
      expect(find.byType(LeagueDetailPage), findsOneWidget);
      expect(find.text('Sololiga'), findsOneWidget);
      expect(find.text('3. Liga · Österreich'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await pumpTransition(tester);
      await tester.tap(find.byType(LeagueStandingCard).last);
      await pumpTransition(tester);
      expect(find.text('Clubliga'), findsOneWidget);
      expect(find.text('7. Liga · International'), findsOneWidget);
    });

    testWidgets('öffnet aus dem Profil einen einzelnen Lauf', (tester) async {
      final startedAt = DateTime(2026, 12, 27, 10, 30);
      const duration = Duration(minutes: 50);
      const distanceInMeters = 10000.0;
      activityRepository
        ..activityHistory = ActivityHistory(
          activities: [
            ActivitySummary(
              id: 'activity-1',
              startedAt: startedAt,
              duration: duration,
              distanceInMeters: distanceInMeters,
            ),
          ],
        )
        ..activities = [
          Activity(
            id: 'activity-1',
            user: const UserPreview(id: 'user-1', name: 'Lena'),
            sport: Sport.run,
            startedAt: startedAt,
            duration: duration,
            distanceInMeters: distanceInMeters,
            route: const [GeoPosition(latitude: 48.4, longitude: 10.0)],
            kilometerTimes: [
              for (var kilometer = 1; kilometer <= 10; kilometer++)
                Duration(minutes: 5 * kilometer),
            ],
          ),
        ];
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');
      await tester.tap(
        find.widgetWithText(Tab, t.translate('user_profile_runs_tab')),
      );
      await pumpTransition(tester);
      // Hinter dem Datum steht die Startzeit.
      expect(find.text('27. Dez. 2026 · 10:30 Uhr'), findsOneWidget);
      await tester.tap(find.byType(ProfileRunCard));
      await pumpTransition(tester);

      expect(find.byType(ActivityPage), findsOneWidget);
      expect(find.text('Sonntag, 27. Dezember 2026'), findsOneWidget);
      expect(find.text('10,00 km'), findsOneWidget);
      expect(find.text('5:00 min/km'), findsOneWidget);
      expect(find.text('12,0 km/h'), findsOneWidget);
      expect(find.text('10:30'), findsOneWidget);
      expect(find.text('11:20'), findsOneWidget);
      expect(find.text('Zwischenzeiten'), findsOneWidget);
      expect(find.text('45:00'), findsOneWidget);
    });

    testWidgets('führt mit der Zurück-Taste zur Karte', (tester) async {
      await pumpHomePage(tester);
      await tapEntry(tester, HomeBottomBar, 'club_title');
      await openDrawer(tester);

      await tester.binding.handlePopRoute();
      await pumpTransition(tester);
      expect(find.byType(HomeDrawer), findsNothing);
      expect(find.byType(ClubPage), findsOneWidget);

      await tester.binding.handlePopRoute();
      await pumpTransition(tester);
      expect(find.byType(WorldMapPage), findsOneWidget);
    });
  });

  group('Einstellungen', () {
    Future<void> pumpSettingsPage(WidgetTester tester) async {
      await pumpHomePage(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'settings_title');
      expect(find.byType(SettingsPage), findsOneWidget);
    }

    /// Der Eintrag in den Einstellungen heißt genauso wie der Button.
    Future<void> confirmSignOut(WidgetTester tester) async {
      await tester.tap(
        find.widgetWithText(TextButton, t.translate('auth_sign_out')),
      );
      await pumpTransition(tester);
    }

    Future<void> goBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await pumpTransition(tester);
    }

    testWidgets('meldet den Benutzer ab', (tester) async {
      await pumpSettingsPage(tester);
      await tapText(tester, 'auth_sign_out');
      expect(
        find.text(t.translate('auth_sign_out_description')),
        findsOneWidget,
      );
      await tapText(tester, 'auth_cancel');
      expect(find.byType(SettingsPage), findsOneWidget);

      authRepository.nextError = AuthErrorType.noConnection;
      await tapText(tester, 'auth_sign_out');
      await confirmSignOut(tester);
      expect(
        find.text(t.translate('auth_no_connection_error')),
        findsOneWidget,
      );
      expect(find.byType(SettingsPage), findsOneWidget);

      await tapText(tester, 'auth_sign_out');
      await confirmSignOut(tester);
      expect(find.byType(SettingsPage), findsNothing);
      expect(find.byType(RegisterPage), findsOneWidget);
    });

    testWidgets('warnt Gäste vor dem Abmelden', (tester) async {
      authRepository.account = const AuthAccount();
      await pumpSettingsPage(tester);
      await tapText(tester, 'auth_sign_out');
      expect(
        find.text(t.translate('auth_sign_out_guest_description')),
        findsOneWidget,
      );
    });

    testWidgets('wechselt die Sprache und behält das Land', (tester) async {
      userRepository.locale = 'de_AT';
      await pumpSettingsPage(tester);
      await tapText(tester, 'settings_language');
      expect(find.byType(BottomSheet), findsOneWidget);
      // Eine Flagge je Sprache und die der aktuellen in den Einstellungen.
      expect(find.byType(CountryFlag), findsNWidgets(3));
      await tapText(tester, 'settings_language_en');
      expect(find.byType(BottomSheet), findsNothing);

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Einstellungen'), findsNothing);
      expect(userRepository.locale, 'en_AT');
    });

    testWidgets('zeigt Strecken in Meilen an', (tester) async {
      activityRepository.activityHistory = ActivityHistory(
        activities: [
          ActivitySummary(
            id: 'activity-1',
            startedAt: DateTime.now(),
            duration: const Duration(minutes: 50),
            distanceInMeters: 8240.0,
          ),
        ],
      );
      await pumpSettingsPage(tester);
      await tapText(tester, 'settings_distance_unit');
      expect(find.byType(BottomSheet), findsOneWidget);
      await tapText(tester, 'distance_unit_miles');
      expect(find.text('Meilen'), findsOneWidget);

      await goBack(tester);
      await openDrawer(tester);
      await tapEntry(tester, HomeDrawer, 'user_profile_own_title');
      Finder inHeader(String text) => find.descendant(
        of: find.byType(ProfileHeader),
        matching: find.text(text),
      );
      expect(inHeader('Saison-Meilen'), findsOneWidget);
      expect(inHeader('5,1 mi'), findsOneWidget);
    });

    testWidgets('fordert eine neue E-Mail-Adresse an', (tester) async {
      await pumpSettingsPage(tester);
      await tapText(tester, 'settings_change_email');
      expect(find.byType(ChangeEmailPage), findsOneWidget);
      expect(find.text('lena@example.com'), findsOneWidget);

      await enterText(tester, 'change_email_new', 'lena@example.com');
      await tapText(tester, 'change_email_button');
      expect(
        find.text(t.translate('change_email_same_email_error')),
        findsOneWidget,
      );

      await enterText(tester, 'change_email_new', 'neu@example.com');
      await tapText(tester, 'change_email_button');
      expect(find.text(t.translate('change_email_sent')), findsOneWidget);
      expect(
        find.text(t.translate('change_email_pending_title')),
        findsOneWidget,
      );
    });

    testWidgets('bietet Gästen keine neue E-Mail-Adresse an', (tester) async {
      authRepository.account = const AuthAccount();
      await pumpSettingsPage(tester);
      expect(
        find.text(t.translate('settings_change_email')),
        findsNothing,
      );
    });

    testWidgets('zeigt die Version der App', (tester) async {
      await pumpSettingsPage(tester);
      await tapText(tester, 'settings_about');
      expect(find.byType(AboutPage), findsOneWidget);
      expect(find.text('1.2.3 (4)'), findsOneWidget);
    });

    testWidgets('sendet eine Bug-Meldung', (tester) async {
      await pumpSettingsPage(tester);
      await tapText(tester, 'settings_bug_report');
      expect(find.byType(FeedbackPage), findsOneWidget);

      await tapText(tester, 'feedback_send');
      expect(
        find.text(t.translate('feedback_empty_subject_error')),
        findsOneWidget,
      );

      await enterText(tester, 'feedback_subject', 'Karte leer');
      await enterText(
        tester,
        'feedback_bug_report_message',
        'Sie bleibt grau.',
      );
      await tapText(tester, 'feedback_send');
      expect(find.byType(FeedbackPage), findsNothing);
      final message = find.text(t.translate('feedback_bug_report_sent'));
      expect(message, findsOneWidget);
      // Die Meldung steht oben und verschwindet von selbst.
      expect(tester.getCenter(message).dy, lessThan(150.0));
      await pumpTransition(tester);
      await pumpTransition(tester);
      expect(message, findsNothing);
      expect(feedbackRepository.sentFeedback.single.title, 'Karte leer');
    });

    testWidgets('löscht das Konto erst nach der Bestätigung', (tester) async {
      await pumpSettingsPage(tester);
      await tapText(tester, 'settings_delete_account');
      // Ohne das Wort ist der Button gesperrt.
      await tapText(tester, 'settings_delete_account_button');
      expect(authRepository.isAccountDeleted, isFalse);

      await tester.enterText(find.byType(TextField), 'löschen');
      await tester.pump();
      await tapText(tester, 'settings_delete_account_button');
      expect(authRepository.isAccountDeleted, isTrue);
      expect(find.byType(SettingsPage), findsNothing);
      expect(find.byType(RegisterPage), findsOneWidget);
    });

    testWidgets('kennzeichnet geplante Funktionen', (tester) async {
      await pumpSettingsPage(tester);
      for (final key in [
        'settings_connect',
        'settings_change_name',
        'settings_homepage',
        'settings_subscription',
        'settings_imprint',
      ]) {
        final tile = find.widgetWithText(ListTile, t.translate(key));
        expect(tester.widget<ListTile>(tile).onTap, isNull);
      }
    });
  });
}
