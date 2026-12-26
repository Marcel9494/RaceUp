import 'package:flutter/material.dart';

import 'icon_header.dart';

/// Zentrierter Hinweis, wenn eine Seite noch keinen Inhalt anzeigen kann.
class InfoView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const InfoView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: IconHeader(icon: icon, title: title, subtitle: description),
      ),
    );
  }
}
