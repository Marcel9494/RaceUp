import 'package:flutter/widgets.dart';

/// Anfangsbuchstaben des ersten und letzten Namens, z. B. LM für Lena Marie
/// Müller. Leer bei Gästen.
String userInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  if (words.isEmpty) {
    return '';
  }
  final initials = words.length == 1
      ? words.first.characters.first
      : words.first.characters.first + words.last.characters.first;
  return initials.toUpperCase();
}
