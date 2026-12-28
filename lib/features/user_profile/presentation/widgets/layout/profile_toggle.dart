import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Umschalter zwischen zwei Ansichten eines Abschnitts.
class ProfileToggle<T> extends StatelessWidget {
  /// Beschriftung je Ansicht.
  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  const ProfileToggle({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero,
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.mutedText,
        selectedBackgroundColor: AppColors.accent.withValues(alpha: 0.14),
        selectedForegroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        textStyle: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600),
      ),
      segments: [
        for (final MapEntry(key: value, value: label) in labels.entries)
          ButtonSegment(
            value: value,
            label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
