import 'package:equatable/equatable.dart';

enum AppUpdateFailureType {
  network,
  unavailable,
  noReleaseFound,
  invalidReleaseTag,
  invalidResponse,
  versionLoadFailed,
}

class AppUpdateFailure extends Equatable {
  final AppUpdateFailureType type;
  final String? message;

  const AppUpdateFailure({required this.type, this.message});

  @override
  List<Object?> get props => [type, message];
}
