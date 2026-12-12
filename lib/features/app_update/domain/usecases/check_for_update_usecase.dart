import 'package:idiomer/features/app_update/domain/entities/app_update_check_result.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';

class CheckForUpdateUseCase {
  final AppUpdateRepository _repository;

  const CheckForUpdateUseCase(this._repository);

  Future<AppUpdateResult<AppUpdateCheckResult>> call() =>
      _repository.checkForUpdate();
}
