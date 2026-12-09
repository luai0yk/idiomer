import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

abstract class ContentRepository {
  Stream<List<CategoryEntity>> watchCategories();

  Stream<List<ContentEntity>> watchContents({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  });

  Stream<ContentDetailEntity?> watchContentDetail(int contentId);

  Stream<ContentDetailEntity?> watchDailyContent({DateTime? date});

  Future<void> toggleFavorite(int contentId);

  Future<void> setFavorite(int contentId, {required bool isFavorite});

  Future<void> clearAllFavorites();
}
