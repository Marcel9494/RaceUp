import '../../consts/distance_consts.dart';

/// Ab diesen Strecken an einem Tag steigt die Stufe um 1.
const List<double> _levelDistances = [5000.0, 10000.0, halfMarathonInMeters];

/// Höchste Stufe, die ein Tag erreichen kann.
const int maxActivityLevel = 4;

/// Stuft einen Tag nach der gelaufenen Strecke ein. 0 steht für keinen Lauf.
int calculateActivityLevel(double distanceInMeters) {
  if (distanceInMeters <= 0.0) {
    return 0;
  }
  return 1 +
      _levelDistances.where((distance) => distanceInMeters >= distance).length;
}
