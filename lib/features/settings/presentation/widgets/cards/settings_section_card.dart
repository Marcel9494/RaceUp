import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/surface_card.dart';

/// Abschnitt der Einstellungen: eine Überschrift und darunter eine Karte mit
/// allen Einträgen.
class SettingsSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> tiles;

  const SettingsSectionCard({
    super.key,
    required this.title,
    required this.tiles,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            contentPadding - cardMargin,
            10.0,
            contentPadding - cardMargin,
            10.0,
          ),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.w800),
          ),
        ),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Column(
            children: [
              for (final (index, tile) in tiles.indexed) ...[
                if (index > 0)
                  const Divider(
                    height: 1.0,
                    indent: 16.0,
                    endIndent: 16.0,
                    color: AppColors.outline,
                  ),
                tile,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
