import 'package:equatable/equatable.dart';

import 'achievement.dart';

/// Wie weit ein Benutzer bei einem Achievement ist.
class AchievementStatus extends Equatable {
  final Achievement achievement;

  /// Bisher bester Wert, in der Einheit von [Achievement.target].
  final double currentValue;

  /// `null`, solange das Achievement nicht erreicht oder das Datum nicht
  /// bekannt ist.
  final DateTime? unlockedAt;

  /// Ob der Wert aus erfundenen Daten stammt.
  final bool isTestData;

  const AchievementStatus({
    required this.achievement,
    required this.currentValue,
    required this.unlockedAt,
    this.isTestData = false,
  });

  bool get isUnlocked => currentValue >= achievement.target;

  /// Fortschritt von 0 bis 1.
  double get progress =>
      isUnlocked ? 1.0 : currentValue / achievement.target;

  @override
  List<Object?> get props => [
    achievement,
    currentValue,
    unlockedAt,
    isTestData,
  ];
}
