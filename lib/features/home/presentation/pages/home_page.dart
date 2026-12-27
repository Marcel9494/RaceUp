import 'package:flutter/material.dart';

import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../club/presentation/pages/club_page.dart';
import '../../../league/presentation/pages/league_ranking_page.dart';
import '../../../world_map/presentation/pages/world_map_page.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_bottom_bar.dart';
import '../widgets/home_drawer.dart';

/// Startseite nach der Anmeldung.
///
/// Beginnt mit der Weltkarte. Über die untere Leiste und die Sidebar wechselt
/// der Benutzer zu den Ranglisten und zu seinem Club.
class HomePage extends StatefulWidget {
  final String name;

  const HomePage({super.key, required this.name});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HomeTab _selectedTab = HomeTab.worldMap;
  bool _isDrawerOpen = false;

  void _selectTab(HomeTab tab) {
    setState(() => _selectedTab = tab);
  }

  Widget _buildTab(HomeTab tab) {
    return switch (tab) {
      HomeTab.leagues => const LeagueRankingPage(),
      HomeTab.worldMap => const WorldMapPage(),
      HomeTab.club => const ClubPage(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Die Zurück-Taste schließt zuerst die Sidebar und führt dann zur Karte.
      canPop: _isDrawerOpen || _selectedTab == HomeTab.worldMap,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _selectTab(HomeTab.worldMap);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: HomeAppBar(selectedTab: _selectedTab),
        drawer: HomeDrawer(
          name: widget.name,
          selectedTab: _selectedTab,
          onTabSelected: _selectTab,
        ),
        // Wischen am linken Rand soll die Karte verschieben.
        drawerEnableOpenDragGesture: false,
        onDrawerChanged: (isOpen) => setState(() => _isDrawerOpen = isOpen),
        body: Stack(
          children: [
            const AccentGlowBackground(),
            Positioned.fill(
              // Behält beim Wechseln den Ausschnitt der Karte.
              child: IndexedStack(
                index: _selectedTab.index,
                children: [for (final tab in HomeTab.values) _buildTab(tab)],
              ),
            ),
          ],
        ),
        bottomNavigationBar: HomeBottomBar(
          selectedTab: _selectedTab,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }
}
