import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/onboarding/onboarding_bloc.dart';
import '../../../../blocs/onboarding/onboarding_event.dart';
import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../l10n/app_localizations.dart';

/// Fehleranzeige, wenn der Onboarding-Status nicht geladen werden konnte.
class OnboardingErrorView extends StatelessWidget {
  const OnboardingErrorView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const AccentGlowBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.translate('onboarding_load_error'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16.0, height: 1.5),
                    ),
                    const SizedBox(height: 24.0),
                    FilledButton(
                      onPressed: () =>
                          context.read<OnboardingBloc>().add(const LoadOnboarding()),
                      child: Text(t.translate('onboarding_retry')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
