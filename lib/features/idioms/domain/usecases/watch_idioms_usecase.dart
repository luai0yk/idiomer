import 'package:idiomer/features/idioms/domain/entities/idiom_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/domain/repositories/idioms_repository.dart';

class WatchIdiomsUseCase {
  final IdiomsRepository _repository;

  const WatchIdiomsUseCase(this._repository);

  Stream<List<IdiomEntity>> call({
    String query = '',
    int? categoryId,
    IdiomType? type,
    IdiomRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    IdiomSortOption sortOption = IdiomSortOption.mostPopular,
  }) {
    return _repository.watchIdioms(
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
