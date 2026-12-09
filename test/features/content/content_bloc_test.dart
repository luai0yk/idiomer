import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/content/data/repositories/content_repository_impl.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/usecases/clear_all_favorites_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_contents_usecase.dart';
import 'package:idiomer/features/content/presentation/bloc/content_bloc.dart';
import 'package:idiomer/features/content/presentation/bloc/content_event.dart';
import 'package:idiomer/features/content/presentation/bloc/content_state.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';

import 'content_local_datasource_test.dart';

void main() {
  late AppDatabase db;
  late ContentRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedTestDatabase(db);
    repository = ContentRepositoryImpl(
      localDataSource: ContentLocalDataSourceImpl(database: db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  blocTest<ContentBloc, ContentState>(
    'ContentBloc loads categories and contents, filters, and toggles favorite',
    build: () => ContentBloc(
      watchContents: WatchContentsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
    ),
    act: (bloc) async {
      bloc.add(const ContentStarted());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const ContentCategorySelected(2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const ContentFavoriteToggled(2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (bloc) {
      expect(bloc.state.status, ContentStatus.loaded);
      expect(bloc.state.categories.length, 2);
      expect(bloc.state.selectedCategoryId, 2);
      expect(bloc.state.contents.length, 1);
      expect(bloc.state.contents.first.id, 2);
      expect(bloc.state.contents.first.isFavorite, isTrue);
    },
  );

  blocTest<FavoritesBloc, ContentState>(
    'FavoritesBloc reflects saved favorites and clears all favorites',
    build: () => FavoritesBloc(
      watchContents: WatchContentsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
      clearAllFavorites: ClearAllFavoritesUseCase(repository),
    ),
    act: (bloc) async {
      await repository.setFavorite(1, isFavorite: true);
      bloc.add(const ContentStarted());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.contents.length, 1);
      bloc.add(const FavoritesClearedRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (bloc) {
      expect(bloc.state.status, ContentStatus.loaded);
      expect(bloc.state.contents, isEmpty);
    },
  );

  blocTest<FavoritesBloc, ContentState>(
    'FavoritesBloc marks isApplyingFilter during clear filters until stream refreshes',
    build: () => FavoritesBloc(
      watchContents: WatchContentsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
      clearAllFavorites: ClearAllFavoritesUseCase(repository),
    ),
    act: (bloc) async {
      await repository.setFavorite(1, isFavorite: true);
      bloc.add(const ContentStarted());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const ContentSearchChanged('no_match_query'));
      await bloc.stream.firstWhere(
        (s) => s.hasActiveFilters && !s.isApplyingFilter && s.contents.isEmpty,
      );
      expect(bloc.state.contents, isEmpty);
      expect(bloc.state.hasActiveFilters, isTrue);

      bloc.add(const ContentFiltersCleared());
      await bloc.stream.firstWhere(
        (s) =>
            !s.hasActiveFilters &&
            !s.isApplyingFilter &&
            s.contents.length == 1,
      );
    },
    verify: (bloc) {
      expect(bloc.state.hasActiveFilters, isFalse);
      expect(bloc.state.isApplyingFilter, isFalse);
      expect(bloc.state.contents.length, 1);
    },
  );

  blocTest<ContentBloc, ContentState>(
    'ContentBloc updates sortOrder via ContentSortChanged and searches variants',
    build: () => ContentBloc(
      watchContents: WatchContentsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
    ),
    act: (bloc) async {
      await db
          .into(db.contentVariants)
          .insert(
            ContentVariantsCompanion.insert(
              contentId: 1,
              variantText: 'shatter the frost',
            ),
          );
      bloc.add(const ContentStarted());
      await bloc.stream.firstWhere((s) => s.status == ContentStatus.loaded);
      expect(bloc.state.sortOption, ContentSortOption.mostPopular);
      expect(bloc.state.contents.map((e) => e.id).toList(), [1, 2]);

      bloc.add(const ContentSortChanged(ContentSortOption.leastPopular));
      await bloc.stream.firstWhere(
        (s) =>
            s.sortOption == ContentSortOption.leastPopular &&
            !s.isApplyingFilter,
      );
      expect(bloc.state.contents.map((e) => e.id).toList(), [2, 1]);

      bloc.add(const ContentSortChanged(ContentSortOption.aToZ));
      await bloc.stream.firstWhere(
        (s) => s.sortOption == ContentSortOption.aToZ && !s.isApplyingFilter,
      );
      expect(bloc.state.contents.map((e) => e.id).toList(), [1, 2]);

      bloc.add(const ContentSortChanged(ContentSortOption.zToA));
      await bloc.stream.firstWhere(
        (s) => s.sortOption == ContentSortOption.zToA && !s.isApplyingFilter,
      );
      expect(bloc.state.contents.map((e) => e.id).toList(), [2, 1]);

      bloc.add(const ContentSortChanged(ContentSortOption.mostPopular));
      await bloc.stream.firstWhere(
        (s) =>
            s.sortOption == ContentSortOption.mostPopular &&
            !s.isApplyingFilter,
      );
      expect(bloc.state.contents.map((e) => e.id).toList(), [1, 2]);

      bloc.add(const ContentSearchChanged('shatter'));
      await bloc.stream.firstWhere(
        (s) => s.query == 'shatter' && !s.isApplyingFilter,
      );
      expect(bloc.state.contents.map((e) => e.id).toList(), [1]);

      bloc.add(const ContentFiltersCleared());
      await bloc.stream.firstWhere(
        (s) => !s.hasActiveFilters && !s.isApplyingFilter,
      );

      bloc.add(const ContentTypeSelected(ContentType.slang));
      await bloc.stream.firstWhere(
        (s) => s.selectedType == ContentType.slang && !s.isApplyingFilter,
      );
      expect(bloc.state.contents.map((e) => e.id).toList(), [2]);

      bloc.add(const ContentRegionSelected(ContentRegion.uk));
      await bloc.stream.firstWhere(
        (s) => s.selectedRegion == ContentRegion.uk && !s.isApplyingFilter,
      );
      expect(bloc.state.contents, isEmpty);
    },
  );
}
