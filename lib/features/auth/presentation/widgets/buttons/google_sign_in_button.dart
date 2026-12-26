import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../blocs/auth/auth_bloc.dart';
import '../../../../../blocs/auth/auth_event.dart';
import '../../../../../core/styles/app_colors.dart';

/// Anmeldung und Registrierung mit einem Google-Konto.
class GoogleSignInButton extends StatelessWidget {
  static const String _logoAsset = 'assets/icons/google_logo.svg';
  static const double _logoSize = 20.0;

  final String text;

  const GoogleSignInButton({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () =>
          context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.08),
        foregroundColor: AppColors.text,
        side: BorderSide.none,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(_logoAsset, width: _logoSize, height: _logoSize),
          const SizedBox(width: 12.0),
          Flexible(child: Text(text)),
        ],
      ),
    );
  }
}
