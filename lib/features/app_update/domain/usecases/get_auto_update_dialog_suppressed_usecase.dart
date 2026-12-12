import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';

class GetAutoUpdateDialogSuppressedUseCase {
  final AppUpdateRepository _repository;

  const GetAutoUpdateDialogSuppressedUseCase(this._repository);

  bool call() => _repository.isAutoUpdateDialogSuppressed();
}
