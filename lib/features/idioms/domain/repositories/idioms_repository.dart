import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_detail_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';

abstract class IdiomsRepository {
  Stream<List<CategoryEntity>> watchCategories();

  Stream<List<IdiomEntity>> watchIdioms({
    String query = '',
    int? categoryId,
    IdiomType? type,
    IdiomRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    IdiomSortOption sortOption = IdiomSortOption.mostPopular,
  });

  Stream<IdiomDetailEntity?> watchIdiomDetail(int idiomId);

  Stream<IdiomDetailEntity?> watchIdiomOfTheDay({DateTime? date});

  Future<void> toggleFavorite(int idiomId);

  Future<void> setFavorite(int idiomId, {required bool isFavorite});

  Future<void> clearAllFavorites();
}
