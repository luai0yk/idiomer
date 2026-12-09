import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class ToggleFavoriteUseCase {
  final ContentRepository _repository;

  const ToggleFavoriteUseCase(this._repository);

  Future<void> call(int contentId) => _repository.toggleFavorite(contentId);
}
