import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract interface class AppVersionDataSource {
  Future<AppUpdateResult<SemanticVersion>> getInstalledVersion();
}

class AppVersionDataSourceImpl implements AppVersionDataSource {
  final Future<String> Function()? _versionLoader;

  const AppVersionDataSourceImpl({Future<String> Function()? versionLoader})
    : _versionLoader = versionLoader;

  @override
  Future<AppUpdateResult<SemanticVersion>> getInstalledVersion() async {
    try {
      final rawVersion = _versionLoader != null
          ? await _versionLoader()
          : (await PackageInfo.fromPlatform()).version;
      final parsed = SemanticVersion.tryParse(rawVersion);
      if (parsed == null) {
        return AppUpdateError(
          AppUpdateFailure(
            type: AppUpdateFailureType.versionLoadFailed,
            message: 'Invalid installed app version: "$rawVersion"',
          ),
        );
      }
      return AppUpdateSuccess(parsed);
    } catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.versionLoadFailed,
          message: error.toString(),
        ),
      );
    }
  }
}
