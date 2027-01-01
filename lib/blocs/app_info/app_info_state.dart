import 'package:equatable/equatable.dart';

import '../../data/helper_models/app_info.dart';

sealed class AppInfoState extends Equatable {
  const AppInfoState();

  @override
  List<Object?> get props => [];
}

final class AppInfoInitial extends AppInfoState {
  const AppInfoInitial();
}

final class AppInfoLoading extends AppInfoState {
  const AppInfoLoading();
}

final class AppInfoLoaded extends AppInfoState {
  final AppInfo appInfo;

  const AppInfoLoaded({required this.appInfo});

  @override
  List<Object?> get props => [appInfo];
}

final class AppInfoFailure extends AppInfoState {
  const AppInfoFailure();
}
