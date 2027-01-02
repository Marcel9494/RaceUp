import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../data/helper_models/settings/distance_unit.dart';
import '../../../../../l10n/app_localizations.dart';

/// Abkürzung einer Einheit in einem Feld, das so groß wie eine Flagge in der
/// Sprachauswahl ist.
class DistanceUnitSymbol extends StatelessWidget {
  final DistanceUnit unit;
  final Size size;

  const DistanceUnitSymbol({super.key, required this.unit, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width,
      height: size.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6.0),
      ),
      child: Text(
        AppLocalizations.of(context).translate(unit.symbolKey),
        style: const TextStyle(
          fontSize: 15.0,
          fontWeight: FontWeight.w700,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
