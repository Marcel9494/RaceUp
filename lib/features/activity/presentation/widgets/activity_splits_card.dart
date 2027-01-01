import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/activity/split_calculator.dart';
import '../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../core/utils/formatters/run_formatter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../data/helper_models/activity_split.dart';
import '../../../../data/models/activity.dart';
import '../../../../l10n/app_localizations.dart';

/// Zwischenzeiten einer Aktivität, eine Zeile je Kilometer.
///
/// Je länger der Balken, desto schneller war der Kilometer.
class ActivitySplitsCard extends StatelessWidget {
  final Activity activity;

  const ActivitySplitsCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final splits = calculateSplits(
      kilometerTimes: activity.kilometerTimes,
      duration: activity.duration,
      distanceInMeters: activity.distanceInMeters,
    );
    final fastest = findFastestKilometer(splits);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t.translate('activity_splits_title'),
            style: const TextStyle(fontSize: 17.0, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4.0),
          if (splits.isEmpty)
            Text(
              t.translate('activity_no_splits'),
              style: const TextStyle(color: AppColors.mutedText),
            )
          else ...[
            if (fastest != null)
              Text(
                t
                    .translate('activity_splits_fastest')
                    .replaceAll('{pace}', formatPace(fastest.pace))
                    .replaceAll('{kilometer}', _formatEnd(t, fastest)),
                style: const TextStyle(
                  fontSize: 13.0,
                  color: AppColors.mutedText,
                ),
              ),
            const SizedBox(height: 8.0),
            _SplitTable(splits: splits, fastest: fastest),
          ],
        ],
      ),
    );
  }
}

class _SplitTable extends StatelessWidget {
  final List<ActivitySplit> splits;

  /// Wird hervorgehoben, wenn gesetzt.
  final ActivitySplit? fastest;

  const _SplitTable({required this.splits, required this.fastest});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final shortestPace = splits
        .map((split) => split.pace)
        .reduce((shortest, pace) => pace < shortest ? pace : shortest);

    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
        3: IntrinsicColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            _HeaderCell(text: t.translate('activity_splits_kilometer')),
            const SizedBox.shrink(),
            _HeaderCell(text: t.translate('activity_splits_pace')),
            _HeaderCell(text: t.translate('activity_splits_time')),
          ],
        ),
        for (final split in splits)
          TableRow(
            children: [
              _ValueCell(text: _formatEnd(t, split)),
              _SplitBar(
                fraction: split.pace <= Duration.zero
                    ? 1.0
                    : shortestPace.inSeconds / split.pace.inSeconds,
                isHighlighted: split == fastest,
              ),
              _ValueCell(text: formatPace(split.pace), isBold: true),
              _ValueCell(text: formatDuration(split.elapsed)),
            ],
          ),
      ],
    );
  }
}

/// Balken, dessen Länge dem Tempo entspricht.
class _SplitBar extends StatelessWidget {
  static const double _height = 10.0;

  /// Anteil an der vollen Breite. Der schnellste Abschnitt hat 1.
  final double fraction;
  final bool isHighlighted;

  const _SplitBar({required this.fraction, required this.isHighlighted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: fraction,
        child: Container(
          height: _height,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(
              alpha: isHighlighted ? 1.0 : 0.4,
            ),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(4.0),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;

  const _HeaderCell({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12.0, 6.0, 0.0, 6.0),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
      ),
    );
  }
}

class _ValueCell extends StatelessWidget {
  final String text;
  final bool isBold;

  const _ValueCell({required this.text, this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12.0, 6.0, 0.0, 6.0),
      child: Text(
        text,
        textAlign: TextAlign.end,
        style: TextStyle(
          fontSize: 14.0,
          fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
          // Dadurch stehen die Ziffern genau untereinander.
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Kilometer, an dem ein Abschnitt endet, z. B. 4 oder 4,80.
String _formatEnd(AppLocalizations t, ActivitySplit split) {
  return formatDistance(
    split.endDistanceInMeters / 1000.0,
    t.locale,
    decimalDigits: split.isFullKilometer ? 0 : 2,
  );
}
