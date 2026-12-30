import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../data/helper_models/profile/chart_period.dart';
import '../../../../../l10n/app_localizations.dart';
import '../dialogs/chart_period_dialog.dart';

/// Wechselt mit den Pfeilen zum Zeitraum davor oder danach. Beim Antippen des
/// Zeitraums öffnet sich ein Dialog zur Auswahl.
class ChartPeriodSelector extends StatelessWidget {
  final ChartPeriod period;

  /// Saison des ersten Laufs und aktuelle Saison.
  final DateTime firstSeason;
  final DateTime lastSeason;
  final ValueChanged<ChartPeriod> onChanged;

  const ChartPeriodSelector({
    super.key,
    required this.period,
    required this.firstSeason,
    required this.lastSeason,
    required this.onChanged,
  });

  Future<void> _selectPeriod(BuildContext context) async {
    final selected = await showChartPeriodDialog(
      context,
      selected: period,
      firstSeason: firstSeason,
      lastSeason: lastSeason,
    );
    if (selected != null && context.mounted) {
      onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Row(
      children: [
        _buildArrow(
          target: period.previous,
          tooltip: t.translate('user_profile_previous_period'),
          icon: Icons.chevron_left_rounded,
        ),
        Expanded(
          child: Center(
            child: Tooltip(
              message: t.translate('user_profile_select_period'),
              child: TextButton(
                onPressed: () => _selectPeriod(context),
                style: TextButton.styleFrom(foregroundColor: AppColors.text),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        period.isMonth
                            ? formatMonth(period.start, t.locale)
                            : '${period.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down_rounded,
                      color: AppColors.accent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildArrow(
          target: period.next,
          tooltip: t.translate('user_profile_next_period'),
          icon: Icons.chevron_right_rounded,
        ),
      ],
    );
  }

  Widget _buildArrow({
    required ChartPeriod target,
    required String tooltip,
    required IconData icon,
  }) {
    return IconButton(
      onPressed: target.isWithin(firstSeason, lastSeason)
          ? () => onChanged(target)
          : null,
      tooltip: tooltip,
      icon: Icon(icon),
    );
  }
}
