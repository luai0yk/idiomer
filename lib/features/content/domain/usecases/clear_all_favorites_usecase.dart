import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class ClearAllFavoritesUseCase {
  final ContentRepository _repository;

  const ClearAllFavoritesUseCase(this._repository);

  Future<void> call() => _repository.clearAllFavorites();
}
