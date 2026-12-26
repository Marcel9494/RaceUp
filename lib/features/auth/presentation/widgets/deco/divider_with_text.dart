import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Trennlinie mit Text in der Mitte, z. B. „oder“.
class DividerWithText extends StatelessWidget {
  final String text;

  const DividerWithText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.outline)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.outline)),
      ],
    );
  }
}
