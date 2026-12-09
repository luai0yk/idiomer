import 'package:idiomer/features/settings/domain/entities/app_settings.dart';
import 'package:idiomer/features/settings/domain/repositories/settings_repository.dart';

class UpdateContentTapActionUseCase {
  final SettingsRepository _repository;

  const UpdateContentTapActionUseCase(this._repository);

  Future<void> call(ContentTapAction action) =>
      _repository.saveContentTapAction(action);
}
