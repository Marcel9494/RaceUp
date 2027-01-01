import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../layout/card_header.dart';

/// Karte mit einem einzelnen Wert der Statistik.
class StatisticCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  /// Ordnet den Wert ein, z. B. als Durchschnitt pro Lauf.
  final String subtitle;

  const StatisticCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(icon: icon, title: title),
          const SizedBox(height: 10.0),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 22.0,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
          ),
        ],
      ),
    );
  }
}
