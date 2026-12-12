import 'package:idiomer/features/app_update/data/datasources/app_update_local_datasource.dart';
import 'package:idiomer/features/app_update/data/datasources/app_version_datasource.dart';
import 'package:idiomer/features/app_update/data/datasources/github_releases_remote_datasource.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_check_result.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';
import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';

class AppUpdateRepositoryImpl implements AppUpdateRepository {
  final AppVersionDataSource _versionDataSource;
  final GithubReleasesRemoteDataSource _remoteDataSource;
  final AppUpdateLocalDataSource _localDataSource;
  final DateTime Function() _now;

  AppUpdateRepositoryImpl({
    required AppVersionDataSource versionDataSource,
    required GithubReleasesRemoteDataSource remoteDataSource,
    required AppUpdateLocalDataSource localDataSource,
    DateTime Function()? now,
  }) : _versionDataSource = versionDataSource,
       _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _now = now ?? DateTime.now;

  @override
  Future<AppUpdateResult<SemanticVersion>> getInstalledVersion() {
    return _versionDataSource.getInstalledVersion();
  }

  @override
  Future<AppUpdateResult<AppUpdateCheckResult>> checkForUpdate() async {
    final installedResult = await _versionDataSource.getInstalledVersion();
    return installedResult.when(
      success: (currentVersion) async {
        final releaseResult = await _remoteDataSource.fetchLatestRelease();
        return releaseResult.when(
          success: (latestRelease) => AppUpdateSuccess(
            AppUpdateCheckResult(
              currentVersion: currentVersion,
              latestRelease: latestRelease,
              checkedAt: _now(),
            ),
          ),
          failure: AppUpdateError.new,
        );
      },
      failure: (failure) async => AppUpdateError(failure),
    );
  }

  @override
  bool isAutoUpdateDialogSuppressed() {
    return _localDataSource.isAutoUpdateDialogSuppressed();
  }

  @override
  Future<void> setAutoUpdateDialogSuppressed(bool suppressed) {
    return _localDataSource.setAutoUpdateDialogSuppressed(suppressed);
  }
}
