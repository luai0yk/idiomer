import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class WatchCategoriesUseCase {
  final ContentRepository _repository;

  const WatchCategoriesUseCase(this._repository);

  Stream<List<CategoryEntity>> call() => _repository.watchCategories();
}
