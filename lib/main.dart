import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'blocs/onboarding/onboarding_bloc.dart';
import 'blocs/onboarding/onboarding_event.dart';
import 'core/styles/app_theme.dart';
import 'data/repositories/onboarding_repository.dart';
import 'features/onboarding/presentation/pages/onboarding_gate_page.dart';
import 'l10n/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Helle Symbole in Status- und Navigationsleiste, passend zum dunklen Design.
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  runApp(
    RepositoryProvider(
      create: (context) => OnboardingRepository(),
      child: const RaceUpApp(),
    ),
  );
}

class RaceUpApp extends StatelessWidget {
  const RaceUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OnboardingBloc(
        onboardingRepository: context.read<OnboardingRepository>(),
      )..add(const LoadOnboarding()),
      child: MaterialApp(
        onGenerateTitle: (context) =>
            AppLocalizations.of(context).translate('app_name'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const OnboardingGatePage(),
      ),
    );
  }
}
