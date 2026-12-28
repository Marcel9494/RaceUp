import 'package:equatable/equatable.dart';

import 'league_scope.dart';

/// Kurzangaben zu einer Liga, z. B. um ihre Rangliste zu öffnen.
class LeaguePreview extends Equatable {
  final LeagueScope scope;

  /// 1 ist die höchste Liga.
  final int level;

  const LeaguePreview({required this.scope, required this.level});

  @override
  List<Object?> get props => [scope, level];
}
