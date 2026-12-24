import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/auth/auth_bloc.dart';
import '../../../../blocs/auth/auth_event.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für die Weltkarte, die Startseite nach der Anmeldung.
class WorldMapPage extends StatelessWidget {
  final String firstName;

  const WorldMapPage({super.key, required this.firstName});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const AccentGlowBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      firstName.isEmpty
                          ? t.translate('world_map_title_without_name')
                          : t
                                .translate('world_map_title')
                                .replaceAll('{name}', firstName),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28.0,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Text(
                      t.translate('world_map_coming_soon'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16.0,
                        height: 1.5,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    TextButton(
                      onPressed: () => context.read<AuthBloc>().add(
                        const AuthSignOutRequested(),
                      ),
                      child: Text(t.translate('auth_sign_out')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
