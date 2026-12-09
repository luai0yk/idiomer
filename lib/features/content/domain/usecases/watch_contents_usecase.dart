import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class WatchContentsUseCase {
  final ContentRepository _repository;

  const WatchContentsUseCase(this._repository);

  Stream<List<ContentEntity>> call({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  }) {
    return _repository.watchContents(
      query: query,
      categoryId: categoryId,
      type: type,
      region: region,
      limit: limit,
      favoritesOnly: favoritesOnly,
      sortOption: sortOption,
    );
  }
}
