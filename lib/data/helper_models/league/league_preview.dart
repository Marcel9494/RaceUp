import 'package:equatable/equatable.dart';

import 'league_scope.dart';
import 'league_type.dart';

/// Kurzangaben zu einer Liga, z. B. um ihre Rangliste zu öffnen.
class LeaguePreview extends Equatable {
  final LeagueType type;
  final LeagueScope scope;

  /// Land (ISO 3166-1) einer nationalen Liga, z. B. `AT`.
  final String? countryCode;

  /// 1 ist die höchste Liga.
  final int level;

  const LeaguePreview({
    required this.type,
    required this.scope,
    required this.countryCode,
    required this.level,
  });

  @override
  List<Object?> get props => [type, scope, countryCode, level];
}
