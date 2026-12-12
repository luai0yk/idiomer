import 'package:idiomer/features/app_update/domain/entities/app_update_check_result.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';

abstract interface class AppUpdateRepository {
  Future<AppUpdateResult<SemanticVersion>> getInstalledVersion();
  Future<AppUpdateResult<AppUpdateCheckResult>> checkForUpdate();
  bool isAutoUpdateDialogSuppressed();
  Future<void> setAutoUpdateDialogSuppressed(bool suppressed);
}
