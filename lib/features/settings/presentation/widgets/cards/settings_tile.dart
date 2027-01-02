import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/text_badge.dart';
import '../../../../../l10n/app_localizations.dart';

/// Eintrag in den Einstellungen.
class SettingsTile extends StatelessWidget {
  static const double iconSize = 22.0;
  static const double _comingSoonOpacity = 0.5;

  final IconData? icon;

  /// Wird statt [icon] angezeigt, z. B. die Flagge der Sprache.
  final Widget? leading;
  final String title;

  /// Aktuelle Auswahl, z. B. die Sprache.
  final String? value;

  /// Warnt vor endgültigen Aktionen und färbt Icon und Titel rot.
  final bool isDestructive;

  /// Zeigt einen Ladekreis, solange die Aktion läuft.
  final bool isLoading;

  /// `null` bei Einträgen, die es noch nicht gibt.
  final VoidCallback? onTap;

  const SettingsTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.value,
    this.isDestructive = false,
    this.isLoading = false,
    required VoidCallback this.onTap,
  }) : assert(
         (icon == null) != (leading == null),
         'Entweder icon oder leading angeben.',
       );

  /// Platzhalter für eine geplante Funktion. Lässt sich nicht antippen.
  const SettingsTile.comingSoon({
    super.key,
    required IconData this.icon,
    required this.title,
  }) : leading = null,
       value = null,
       isDestructive = false,
       isLoading = false,
       onTap = null;

  bool get _isComingSoon => onTap == null;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : null;
    final opacity = _isComingSoon ? _comingSoonOpacity : 1.0;

    return ListTile(
      leading: Opacity(
        opacity: opacity,
        child:
            leading ??
            Icon(icon, size: iconSize, color: color ?? AppColors.accent),
      ),
      title: Opacity(
        opacity: opacity,
        child: Text(title, style: TextStyle(fontSize: 15.0, color: color)),
      ),
      trailing: _buildTrailing(context),
      onTap: isLoading ? null : onTap,
    );
  }

  Widget _buildTrailing(BuildContext context) {
    final value = this.value;
    if (_isComingSoon) {
      return TextBadge(
        text: AppLocalizations.of(context).translate('settings_coming_soon'),
      );
    }
    if (isLoading) {
      return const SizedBox.square(
        dimension: 20.0,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null) ...[
          Text(
            value,
            style: const TextStyle(fontSize: 14.0, color: AppColors.mutedText),
          ),
          const SizedBox(width: 4.0),
        ],
        const Icon(
          Icons.chevron_right_rounded,
          size: 20.0,
          color: AppColors.mutedText,
        ),
      ],
    );
  }
}
