import 'package:equatable/equatable.dart';

sealed class AppInfoEvent extends Equatable {
  const AppInfoEvent();

  @override
  List<Object?> get props => [];
}

final class LoadAppInfo extends AppInfoEvent {
  const LoadAppInfo();
}
