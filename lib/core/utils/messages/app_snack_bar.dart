import 'package:flutter/material.dart';

import '../../styles/app_colors.dart';

/// Zeigt einen kurzen Hinweis am unteren Bildschirmrand.
void showAppSnackBar(
  BuildContext context, {
  required String message,
  bool isError = true,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_rounded : Icons.check_circle_rounded,
              color: isError ? AppColors.error : AppColors.accent,
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.text),
              ),
            ),
          ],
        ),
      ),
    );
}
