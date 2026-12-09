import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/favorites/presentation/pages/favorites_page.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';
import 'package:idiomer/features/content/domain/usecases/clear_all_favorites_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_contents_usecase.dart';
import 'package:idiomer/features/content/presentation/bloc/content_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubContentRepository implements ContentRepository {
  final List<ContentEntity> favorites;

  _StubContentRepository(this.favorites);

  @override
  Stream<List<CategoryEntity>> watchCategories() => Stream.value(const []);

  @override
  Stream<List<ContentEntity>> watchContents({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  }) => Stream.value(favorites);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

  testWidgets(
    'FavoritesPage shows settings icon in empty and populated states and navigates to settings',
    (tester) async {
      final emptyRepo = _StubContentRepository(const []);
      final emptyBloc = FavoritesBloc(
        watchContents: WatchContentsUseCase(emptyRepo),
        watchCategories: WatchCategoriesUseCase(emptyRepo),
        toggleFavorite: ToggleFavoriteUseCase(emptyRepo),
        clearAllFavorites: ClearAllFavoritesUseCase(emptyRepo),
      )..add(const ContentStarted());
      addTearDown(emptyBloc.close);

      final emptyRouter = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider.value(
              value: emptyBloc,
              child: const FavoritesPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (_, _) => const Scaffold(body: Text('Settings Target')),
          ),
        ],
      );
      addTearDown(emptyRouter.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: emptyRouter,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.settings), findsOneWidget);
      expect(find.byIcon(AppIcons.clear), findsNothing);

      final populatedRepo = _StubContentRepository(const [
        ContentEntity(
          id: 1,
          englishText: 'Break the ice',
          arabicText: 'كسر الجليد',
          isFavorite: true,
        ),
      ]);
      final populatedBloc = FavoritesBloc(
        watchContents: WatchContentsUseCase(populatedRepo),
        watchCategories: WatchCategoriesUseCase(populatedRepo),
        toggleFavorite: ToggleFavoriteUseCase(populatedRepo),
        clearAllFavorites: ClearAllFavoritesUseCase(populatedRepo),
      )..add(const ContentStarted());
      addTearDown(populatedBloc.close);

      final populatedRouter = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => BlocProvider.value(
              value: populatedBloc,
              child: const FavoritesPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (_, _) => const Scaffold(body: Text('Settings Target')),
          ),
        ],
      );
      addTearDown(populatedRouter.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: populatedRouter,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.clear), findsOneWidget);
      expect(find.byIcon(AppIcons.settings), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.settings));
      await tester.pumpAndSettle();

      expect(find.text('Settings Target'), findsOneWidget);
    },
  );
}
