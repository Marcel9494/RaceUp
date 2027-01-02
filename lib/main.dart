import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'blocs/account/account_bloc.dart';
import 'blocs/account/account_event.dart';
import 'blocs/activity/activity_bloc.dart';
import 'blocs/activity_detail/activity_detail_bloc.dart';
import 'blocs/activity_route/activity_route_bloc.dart';
import 'blocs/app_info/app_info_bloc.dart';
import 'blocs/app_info/app_info_event.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/feedback/feedback_bloc.dart';
import 'blocs/location/location_bloc.dart';
import 'blocs/onboarding/onboarding_bloc.dart';
import 'blocs/onboarding/onboarding_event.dart';
import 'blocs/run_recording/run_recording_bloc.dart';
import 'blocs/session/session_bloc.dart';
import 'blocs/session/session_event.dart';
import 'blocs/settings/settings_bloc.dart';
import 'blocs/settings/settings_event.dart';
import 'blocs/settings/settings_state.dart';
import 'blocs/user/user_bloc.dart';
import 'blocs/user_profile/user_profile_bloc.dart';
import 'core/consts/route_consts.dart';
import 'core/styles/app_theme.dart';
import 'core/widgets/distance_unit_scope.dart';
import 'data/helper_models/achievement/achievement_status.dart';
import 'data/helper_models/activity_link.dart';
import 'data/helper_models/club_preview.dart';
import 'data/helper_models/feedback_type.dart';
import 'data/helper_models/league/league_preview.dart';
import 'data/helper_models/settings/app_settings.dart';
import 'data/helper_models/user_preview.dart';
import 'data/repositories/activity_repository.dart';
import 'data/repositories/app_info_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/club_repository.dart';
import 'data/repositories/feedback_repository.dart';
import 'data/repositories/league_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/repositories/onboarding_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/user_repository.dart';
import 'features/achievement/presentation/pages/achievements_page.dart';
import 'features/activity/presentation/pages/activity_page.dart';
import 'features/auth/presentation/pages/forgot_password_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/club/presentation/pages/club_detail_page.dart';
import 'features/league/presentation/pages/league_detail_page.dart';
import 'features/onboarding/presentation/pages/onboarding_gate_page.dart';
import 'features/run_recording/presentation/pages/run_recording_page.dart';
import 'features/settings/presentation/pages/about_page.dart';
import 'features/settings/presentation/pages/change_email_page.dart';
import 'features/settings/presentation/pages/feedback_page.dart';
import 'features/settings/presentation/pages/settings_page.dart';
import 'features/user_profile/presentation/pages/user_profile_page.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Helle Symbole in Status- und Navigationsleiste, passend zum dunklen Design.
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  const supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    throw StateError(
      'Supabase ist nicht eingerichtet. Starte die App mit '
      '--dart-define-from-file=supabase.json',
    );
  }
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => OnboardingRepository()),
        RepositoryProvider(create: (context) => SettingsRepository()),
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => UserRepository()),
        RepositoryProvider(create: (context) => LocationRepository()),
        RepositoryProvider(create: (context) => ActivityRepository()),
        RepositoryProvider(create: (context) => LeagueRepository()),
        RepositoryProvider(create: (context) => ClubRepository()),
        RepositoryProvider(create: (context) => AppInfoRepository()),
        RepositoryProvider(create: (context) => FeedbackRepository()),
      ],
      child: const RaceUpApp(),
    ),
  );
}

class RaceUpApp extends StatelessWidget {
  const RaceUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SettingsBloc(
            settingsRepository: context.read<SettingsRepository>(),
          )..add(const LoadSettings()),
        ),
        BlocProvider(
          create: (context) => OnboardingBloc(
            onboardingRepository: context.read<OnboardingRepository>(),
          )..add(const LoadOnboarding()),
        ),
        BlocProvider(
          // Sofort starten, damit kein Link verloren geht, der die App öffnet.
          lazy: false,
          create: (context) => SessionBloc(
            authRepository: context.read<AuthRepository>(),
          )..add(const WatchSession()),
        ),
        BlocProvider(
          create: (context) =>
              AuthBloc(authRepository: context.read<AuthRepository>()),
        ),
        BlocProvider(
          // Sofort starten, damit das Konto auf jeder Seite bekannt ist.
          lazy: false,
          create: (context) =>
              AccountBloc(authRepository: context.read<AuthRepository>())
                ..add(const WatchAccount()),
        ),
        BlocProvider(
          create: (context) =>
              UserBloc(userRepository: context.read<UserRepository>()),
        ),
        BlocProvider(
          create: (context) => LocationBloc(
            locationRepository: context.read<LocationRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => ActivityBloc(
            activityRepository: context.read<ActivityRepository>(),
          ),
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) =>
            _RaceUpMaterialApp(settings: state.settings),
      ),
    );
  }
}

/// Design, Sprache und Seiten der App.
class _RaceUpMaterialApp extends StatelessWidget {
  final AppSettings settings;

  const _RaceUpMaterialApp({required this.settings});

  @override
  Widget build(BuildContext context) {
    final languageCode = settings.languageCode;

    return MaterialApp(
      onGenerateTitle: (context) =>
          AppLocalizations.of(context).translate('app_name'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      // Ohne Auswahl gilt die Sprache des Geräts.
      locale: languageCode == null ? null : Locale(languageCode),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => DistanceUnitScope(
        unit: settings.distanceUnit,
        child: child!,
      ),
      home: const OnboardingGatePage(),
      routes: {
        loginRoute: (context) => const LoginPage(),
        forgotPasswordRoute: (context) => ForgotPasswordPage(
          initialEmail:
              ModalRoute.of(context)?.settings.arguments as String? ?? '',
        ),
        settingsRoute: (context) => const SettingsPage(),
        changeEmailRoute: (context) => const ChangeEmailPage(),
        aboutRoute: (context) => BlocProvider(
          create: (context) => AppInfoBloc(
            appInfoRepository: context.read<AppInfoRepository>(),
          )..add(const LoadAppInfo()),
          child: const AboutPage(),
        ),
        feedbackRoute: (context) => BlocProvider(
          create: (context) => FeedbackBloc(
            feedbackRepository: context.read<FeedbackRepository>(),
            appInfoRepository: context.read<AppInfoRepository>(),
          ),
          child: FeedbackPage(
            type: ModalRoute.of(context)!.settings.arguments! as FeedbackType,
          ),
        ),
        runRecordingRoute: (context) => BlocProvider(
          create: (context) => RunRecordingBloc(
            locationRepository: context.read<LocationRepository>(),
            activityRepository: context.read<ActivityRepository>(),
          ),
          child: const RunRecordingPage(),
        ),
        activityRoute: (context) => BlocProvider(
          create: (context) => ActivityDetailBloc(
            activityRepository: context.read<ActivityRepository>(),
          ),
          child: ActivityPage(
            link: ModalRoute.of(context)!.settings.arguments! as ActivityLink,
          ),
        ),
        clubRoute: (context) => ClubDetailPage(
          club: ModalRoute.of(context)!.settings.arguments! as ClubPreview,
        ),
        achievementsRoute: (context) => AchievementsPage(
          achievements:
              ModalRoute.of(context)!.settings.arguments!
                  as List<AchievementStatus>,
        ),
        leagueRankingRoute: (context) => LeagueDetailPage(
          league:
              ModalRoute.of(context)!.settings.arguments! as LeaguePreview,
        ),
        userProfileRoute: (context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => UserProfileBloc(
                userRepository: context.read<UserRepository>(),
                activityRepository: context.read<ActivityRepository>(),
                leagueRepository: context.read<LeagueRepository>(),
                clubRepository: context.read<ClubRepository>(),
              ),
            ),
            BlocProvider(
              create: (context) => ActivityRouteBloc(
                activityRepository: context.read<ActivityRepository>(),
              ),
            ),
          ],
          child: UserProfilePage(
            user: ModalRoute.of(context)!.settings.arguments! as UserPreview,
          ),
        ),
      },
    );
  }
}
