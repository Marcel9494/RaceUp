import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/onboarding/onboarding_bloc.dart';
import '../../../../blocs/onboarding/onboarding_event.dart';
import '../../../../blocs/onboarding/onboarding_state.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/animations/club_animation.dart';
import '../widgets/animations/league_system_animation.dart';
import '../widgets/animations/league_table_animation.dart';
import '../widgets/animations/run_route_animation.dart';
import '../widgets/animations/world_map_animation.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../widgets/onboarding_slide.dart';

/// Erklärt beim ersten Start in fünf kurzen Seiten das Spielprinzip der App.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(page);
      return;
    }
    _pageController.animateToPage(
      page,
      duration: pageTransitionDuration,
      curve: Curves.easeInOut,
    );
  }

  void _completeOnboarding() {
    context.read<OnboardingBloc>().add(const CompleteOnboarding());
  }

  List<Widget> _buildSlides(AppLocalizations t, int currentPage) {
    return [
      OnboardingSlide(
        title: t.translate('onboarding_run_title'),
        description: t.translate('onboarding_run_description'),
        illustration: RunRouteAnimation(isActive: currentPage == 0),
      ),
      OnboardingSlide(
        title: t.translate('onboarding_league_title'),
        description: t.translate('onboarding_league_description'),
        illustration: LeagueTableAnimation(isActive: currentPage == 1),
      ),
      OnboardingSlide(
        title: t.translate('onboarding_league_system_title'),
        description: t.translate('onboarding_league_system_description'),
        illustration: LeagueSystemAnimation(isActive: currentPage == 2),
      ),
      OnboardingSlide(
        title: t.translate('onboarding_club_title'),
        description: t.translate('onboarding_club_description'),
        illustration: ClubAnimation(isActive: currentPage == 3),
      ),
      OnboardingSlide(
        title: t.translate('onboarding_map_title'),
        description: t.translate('onboarding_map_description'),
        illustration: WorldMapAnimation(isActive: currentPage == 4),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return BlocBuilder<OnboardingBloc, OnboardingState>(
      builder: (context, state) {
        final currentPage = state is OnboardingLoaded ? state.currentPage : 0;
        final slides = _buildSlides(t, currentPage);
        final isLastPage = currentPage == slides.length - 1;

        return PopScope(
          // Die Zurück-Taste führt zuerst zur vorherigen Onboarding-Seite.
          canPop: currentPage == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _goToPage(currentPage - 1);
            }
          },
          child: Scaffold(
            body: Stack(
              children: [
                const AccentGlowBackground(),
                SafeArea(
                  child: Column(
                    children: [
                      _buildTopBar(
                        t,
                        currentPage: currentPage,
                        pageCount: slides.length,
                        isLastPage: isLastPage,
                      ),
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (page) => context
                              .read<OnboardingBloc>()
                              .add(ChangeOnboardingPage(page: page)),
                          children: slides,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          24.0,
                          16.0,
                          24.0,
                          16.0,
                        ),
                        child: _buildPrimaryButton(
                          t,
                          currentPage: currentPage,
                          isLastPage: isLastPage,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Fortschrittsbalken und daneben die Möglichkeit zum Überspringen.
  Widget _buildTopBar(
    AppLocalizations t, {
    required int currentPage,
    required int pageCount,
    required bool isLastPage,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24.0, 8.0, 12.0, 0.0),
      child: Row(
        children: [
          Expanded(
            child: OnboardingPageIndicator(
              currentPage: currentPage,
              pageCount: pageCount,
            ),
          ),
          const SizedBox(width: 8.0),
          // Bleibt auf der letzten Seite unsichtbar im Layout, damit die
          // Fortschrittsbalken nicht springen.
          Visibility(
            visible: !isLastPage,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: TextButton(
              onPressed: _completeOnboarding,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.mutedText,
              ),
              child: Text(t.translate('onboarding_skip')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(
    AppLocalizations t, {
    required int currentPage,
    required bool isLastPage,
  }) {
    return FilledButton(
      onPressed: isLastPage
          ? _completeOnboarding
          : () => _goToPage(currentPage + 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              t.translate(isLastPage ? 'onboarding_start' : 'onboarding_next'),
            ),
          ),
          const SizedBox(width: 8.0),
          const Icon(Icons.arrow_forward_rounded, size: 18.0),
        ],
      ),
    );
  }
}
