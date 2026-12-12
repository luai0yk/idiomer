import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';

class SetAutoUpdateDialogSuppressedUseCase {
  final AppUpdateRepository _repository;

  const SetAutoUpdateDialogSuppressedUseCase(this._repository);

  Future<void> call(bool suppressed) =>
      _repository.setAutoUpdateDialogSuppressed(suppressed);
}
