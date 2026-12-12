import 'package:equatable/equatable.dart';
import 'package:idiomer/features/app_update/domain/entities/app_release_info.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';

/// Result of comparing the installed version against the latest published release.
class AppUpdateCheckResult extends Equatable {
  final SemanticVersion currentVersion;
  final AppReleaseInfo latestRelease;
  final DateTime checkedAt;

  const AppUpdateCheckResult({
    required this.currentVersion,
    required this.latestRelease,
    required this.checkedAt,
  });

  bool get isUpdateAvailable => latestRelease.version > currentVersion;

  @override
  List<Object?> get props => [currentVersion, latestRelease, checkedAt];
}
