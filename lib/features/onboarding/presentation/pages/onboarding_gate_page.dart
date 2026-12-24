import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/onboarding/onboarding_bloc.dart';
import '../../../../blocs/onboarding/onboarding_state.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/pages/authentication_gate_page.dart';
import '../widgets/onboarding_error_view.dart';
import 'onboarding_page.dart';

/// Einstieg in die App.
///
/// Zeigt beim ersten Start das Onboarding und danach die Authentifizierung.
class OnboardingGatePage extends StatelessWidget {
  const OnboardingGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listenWhen: (previous, current) =>
          current is OnboardingLoaded && current.hasSaveFailed,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).translate('onboarding_save_error'),
            ),
          ),
        );
      },
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: pageTransitionDuration,
          child: switch (state) {
            OnboardingInitial() || OnboardingLoading() => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            OnboardingFailure() => const OnboardingErrorView(),
            OnboardingLoaded(:final onboardingStatus) =>
              onboardingStatus.isCompleted
                  ? const AuthenticationGatePage()
                  : const OnboardingPage(),
          },
        );
      },
    );
  }
}
