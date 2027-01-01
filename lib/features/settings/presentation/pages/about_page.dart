import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/app_info/app_info_bloc.dart';
import '../../../../blocs/app_info/app_info_state.dart';
import '../../../../core/consts/app_consts.dart';
import '../../../../core/consts/layout_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/messages/app_snack_bar.dart';
import '../../../../core/widgets/icon_header.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../l10n/app_localizations.dart';

/// Zeigt die installierte Version und den Entwickler der App.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  void _onAppInfoStateChanged(BuildContext context, AppInfoState state) {
    if (state is AppInfoFailure) {
      showAppSnackBar(
        context,
        message: AppLocalizations.of(context).translate('about_load_error'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('settings_about'))),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(cardMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18.0),
                IconHeader(
                  title: t.translate('app_name'),
                  subtitle: t.translate('about_subtitle'),
                ),
                const SizedBox(height: 24.0),
                BlocConsumer<AppInfoBloc, AppInfoState>(
                  listener: _onAppInfoStateChanged,
                  builder: (context, state) => _buildDetails(t, state),
                ),
                const SizedBox(height: 20.0),
                _buildOrigin(t),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(AppLocalizations t, AppInfoState state) {
    return SurfaceCard(
      child: Column(
        children: [
          _AboutRow(
            icon: Icons.verified_rounded,
            label: t.translate('about_version'),
            value: switch (state) {
              AppInfoLoaded(:final appInfo) =>
                t
                    .translate('about_version_value')
                    .replaceAll('{version}', appInfo.version)
                    .replaceAll('{build}', appInfo.buildNumber),
              _ => '-',
            },
          ),
          const Divider(height: 25.0, color: AppColors.outline),
          _AboutRow(
            icon: Icons.code_rounded,
            label: t.translate('about_developer'),
            value: developerName,
          ),
        ],
      ),
    );
  }

  Widget _buildOrigin(AppLocalizations t) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.favorite_rounded, size: 16.0, color: AppColors.error),
        const SizedBox(width: 6.0),
        Text(
          t.translate('about_made_in_germany'),
          style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
        ),
      ],
    );
  }
}

class _AboutRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AboutRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20.0, color: AppColors.accent),
        const SizedBox(width: 12.0),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: AppColors.mutedText),
          ),
        ),
        const SizedBox(width: 12.0),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
