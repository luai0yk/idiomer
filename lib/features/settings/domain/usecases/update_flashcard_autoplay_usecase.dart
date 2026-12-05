import 'package:idiomer/features/settings/domain/repositories/settings_repository.dart';

class UpdateFlashcardAutoplayUseCase {
  final SettingsRepository _repository;

  const UpdateFlashcardAutoplayUseCase(this._repository);

  Future<void> call(bool autoplay) =>
      _repository.saveFlashcardAutoplay(autoplay);
}
