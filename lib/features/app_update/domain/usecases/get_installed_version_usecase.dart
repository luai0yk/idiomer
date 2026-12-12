import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';
import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';

class GetInstalledVersionUseCase {
  final AppUpdateRepository _repository;

  const GetInstalledVersionUseCase(this._repository);

  Future<AppUpdateResult<SemanticVersion>> call() =>
      _repository.getInstalledVersion();
}
