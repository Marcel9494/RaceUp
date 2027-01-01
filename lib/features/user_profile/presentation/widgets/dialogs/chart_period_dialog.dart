import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/date_formatter.dart';
import '../../../../../data/helper_models/profile/chart_period.dart';
import '../../../../../l10n/app_localizations.dart';

/// Lässt den Benutzer ein ganzes Jahr oder einen Monat für das Diagramm
/// auswählen.
///
/// Gibt `null` zurück, wenn er den Dialog abbricht.
Future<ChartPeriod?> showChartPeriodDialog(
  BuildContext context, {
  required ChartPeriod selected,
  required DateTime firstSeason,
  required DateTime lastSeason,
}) {
  return showDialog<ChartPeriod>(
    context: context,
    builder: (context) => _ChartPeriodDialog(
      selected: selected,
      firstSeason: firstSeason,
      lastSeason: lastSeason,
    ),
  );
}

class _ChartPeriodDialog extends StatefulWidget {
  final ChartPeriod selected;
  final DateTime firstSeason;
  final DateTime lastSeason;

  const _ChartPeriodDialog({
    required this.selected,
    required this.firstSeason,
    required this.lastSeason,
  });

  @override
  State<_ChartPeriodDialog> createState() => _ChartPeriodDialogState();
}

class _ChartPeriodDialogState extends State<_ChartPeriodDialog> {
  static const int _monthsPerRow = 3;
  static const double _spacing = 8.0;
  static const double _borderRadius = 12.0;

  late int _year = widget.selected.year;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(t.translate('user_profile_select_period')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _spacing,
          children: [
            _buildYearRow(t),
            _buildPeriodButton(
              period: ChartPeriod.year(_year),
              label: t.translate('user_profile_whole_year'),
            ),
            for (
              var firstMonth = 1;
              firstMonth <= DateTime.monthsPerYear;
              firstMonth += _monthsPerRow
            )
              Row(
                spacing: _spacing,
                children: [
                  for (
                    var month = firstMonth;
                    month < firstMonth + _monthsPerRow;
                    month++
                  )
                    Expanded(
                      child: _buildPeriodButton(
                        period: ChartPeriod.month(_year, month),
                        label: formatShortMonth(
                          DateTime.utc(_year, month),
                          t.locale,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.translate('user_profile_cancel')),
        ),
      ],
    );
  }

  Widget _buildYearRow(AppLocalizations t) {
    return Row(
      children: [
        IconButton(
          onPressed: _year > widget.firstSeason.year
              ? () => setState(() => _year--)
              : null,
          tooltip: t.translate('user_profile_previous_year'),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            '$_year',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          onPressed: _year < widget.lastSeason.year
              ? () => setState(() => _year++)
              : null,
          tooltip: t.translate('user_profile_next_year'),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }

  /// Zeiträume ohne Saison lassen sich nicht auswählen.
  Widget _buildPeriodButton({
    required ChartPeriod period,
    required String label,
  }) {
    final isSelected = period == widget.selected;

    return TextButton(
      onPressed: period.isWithin(widget.firstSeason, widget.lastSeason)
          ? () => Navigator.of(context).pop(period)
          : null,
      style: TextButton.styleFrom(
        foregroundColor: isSelected ? AppColors.accent : AppColors.text,
        backgroundColor: isSelected
            ? AppColors.accent.withValues(alpha: 0.14)
            : null,
        side: BorderSide(
          color: isSelected ? AppColors.accent : AppColors.outline,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
