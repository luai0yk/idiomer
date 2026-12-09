import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';

class ContentRepositoryImpl implements ContentRepository {
  final ContentLocalDataSource _localDataSource;

  const ContentRepositoryImpl({required ContentLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  @override
  Stream<List<CategoryEntity>> watchCategories() =>
      _localDataSource.watchCategories();

  @override
  Stream<List<ContentEntity>> watchContents({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  }) {
    return _localDataSource.watchContents(
      query: query,
      categoryId: categoryId,
      type: type,
      region: region,
      limit: limit,
      favoritesOnly: favoritesOnly,
      sortOption: sortOption,
    );
  }

  @override
  Stream<ContentDetailEntity?> watchContentDetail(int contentId) =>
      _localDataSource.watchContentDetail(contentId);

  @override
  Stream<ContentDetailEntity?> watchDailyContent({DateTime? date}) =>
      _localDataSource.watchDailyContent(date: date);

  @override
  Future<void> toggleFavorite(int contentId) =>
      _localDataSource.toggleFavorite(contentId);

  @override
  Future<void> setFavorite(int contentId, {required bool isFavorite}) =>
      _localDataSource.setFavorite(contentId, isFavorite: isFavorite);

  @override
  Future<void> clearAllFavorites() => _localDataSource.clearAllFavorites();
}
