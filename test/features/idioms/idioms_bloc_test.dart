import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/idioms/data/datasources/idioms_local_datasource.dart';
import 'package:idiomer/features/idioms/data/repositories/idioms_repository_impl.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/domain/usecases/clear_all_favorites_usecase.dart';
import 'package:idiomer/features/idioms/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/idioms/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/idioms/domain/usecases/watch_idioms_usecase.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_bloc.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_event.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_state.dart';

import 'idioms_local_datasource_test.dart';

void main() {
  late AppDatabase db;
  late IdiomsRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedTestDatabase(db);
    repository = IdiomsRepositoryImpl(
      localDataSource: IdiomsLocalDataSourceImpl(database: db),
    );
  });

  tearDown(() async {
    await db.close();
  });

  blocTest<IdiomsBloc, IdiomsState>(
    'IdiomsBloc loads categories and idioms, filters, and toggles favorite',
    build: () => IdiomsBloc(
      watchIdioms: WatchIdiomsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
    ),
    act: (bloc) async {
      bloc.add(const IdiomsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const IdiomsCategorySelected(2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const IdiomsFavoriteToggled(2));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (bloc) {
      expect(bloc.state.status, IdiomsStatus.loaded);
      expect(bloc.state.categories.length, 2);
      expect(bloc.state.selectedCategoryId, 2);
      expect(bloc.state.idioms.length, 1);
      expect(bloc.state.idioms.first.id, 2);
      expect(bloc.state.idioms.first.isFavorite, isTrue);
    },
  );

  blocTest<FavoritesBloc, IdiomsState>(
    'FavoritesBloc reflects saved favorites and clears all favorites',
    build: () => FavoritesBloc(
      watchIdioms: WatchIdiomsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
      clearAllFavorites: ClearAllFavoritesUseCase(repository),
    ),
    act: (bloc) async {
      await repository.setFavorite(1, isFavorite: true);
      bloc.add(const IdiomsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.idioms.length, 1);
      bloc.add(const FavoritesClearedRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    verify: (bloc) {
      expect(bloc.state.status, IdiomsStatus.loaded);
      expect(bloc.state.idioms, isEmpty);
    },
  );

  blocTest<FavoritesBloc, IdiomsState>(
    'FavoritesBloc marks isApplyingFilter during clear filters until stream refreshes',
    build: () => FavoritesBloc(
      watchIdioms: WatchIdiomsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
      clearAllFavorites: ClearAllFavoritesUseCase(repository),
    ),
    act: (bloc) async {
      await repository.setFavorite(1, isFavorite: true);
      bloc.add(const IdiomsStarted());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const IdiomsSearchChanged('no_match_query'));
      await bloc.stream.firstWhere(
        (s) => s.hasActiveFilters && !s.isApplyingFilter && s.idioms.isEmpty,
      );
      expect(bloc.state.idioms, isEmpty);
      expect(bloc.state.hasActiveFilters, isTrue);

      bloc.add(const IdiomsFiltersCleared());
      await bloc.stream.firstWhere(
        (s) =>
            !s.hasActiveFilters && !s.isApplyingFilter && s.idioms.length == 1,
      );
    },
    verify: (bloc) {
      expect(bloc.state.hasActiveFilters, isFalse);
      expect(bloc.state.isApplyingFilter, isFalse);
      expect(bloc.state.idioms.length, 1);
    },
  );

  blocTest<IdiomsBloc, IdiomsState>(
    'IdiomsBloc updates sortOrder via IdiomsSortChanged and searches variants',
    build: () => IdiomsBloc(
      watchIdioms: WatchIdiomsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
    ),
    act: (bloc) async {
      await db
          .into(db.idiomVariants)
          .insert(
            IdiomVariantsCompanion.insert(
              idiomId: 1,
              variantText: 'shatter the frost',
            ),
          );
      bloc.add(const IdiomsStarted());
      await bloc.stream.firstWhere((s) => s.status == IdiomsStatus.loaded);
      expect(bloc.state.sortOption, IdiomSortOption.mostPopular);
      expect(bloc.state.idioms.map((e) => e.id).toList(), [1, 2]);

      bloc.add(const IdiomsSortChanged(IdiomSortOption.leastPopular));
      await bloc.stream.firstWhere(
        (s) =>
            s.sortOption == IdiomSortOption.leastPopular && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms.map((e) => e.id).toList(), [2, 1]);

      bloc.add(const IdiomsSortChanged(IdiomSortOption.aToZ));
      await bloc.stream.firstWhere(
        (s) => s.sortOption == IdiomSortOption.aToZ && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms.map((e) => e.id).toList(), [1, 2]);

      bloc.add(const IdiomsSortChanged(IdiomSortOption.zToA));
      await bloc.stream.firstWhere(
        (s) => s.sortOption == IdiomSortOption.zToA && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms.map((e) => e.id).toList(), [2, 1]);

      bloc.add(const IdiomsSortChanged(IdiomSortOption.mostPopular));
      await bloc.stream.firstWhere(
        (s) =>
            s.sortOption == IdiomSortOption.mostPopular && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms.map((e) => e.id).toList(), [1, 2]);

      bloc.add(const IdiomsSearchChanged('shatter'));
      await bloc.stream.firstWhere(
        (s) => s.query == 'shatter' && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms.map((e) => e.id).toList(), [1]);

      bloc.add(const IdiomsFiltersCleared());
      await bloc.stream.firstWhere(
        (s) => !s.hasActiveFilters && !s.isApplyingFilter,
      );

      bloc.add(const IdiomsTypeSelected(IdiomType.slang));
      await bloc.stream.firstWhere(
        (s) => s.selectedType == IdiomType.slang && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms.map((e) => e.id).toList(), [2]);

      bloc.add(const IdiomsRegionSelected(IdiomRegion.uk));
      await bloc.stream.firstWhere(
        (s) => s.selectedRegion == IdiomRegion.uk && !s.isApplyingFilter,
      );
      expect(bloc.state.idioms, isEmpty);
    },
  );
}
