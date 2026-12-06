import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/favorites/presentation/pages/favorites_page.dart';
import 'package:idiomer/features/idioms/data/datasources/idioms_local_datasource.dart';
import 'package:idiomer/features/idioms/data/repositories/idioms_repository_impl.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/usecases/clear_all_favorites_usecase.dart';
import 'package:idiomer/features/idioms/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/idioms/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/idioms/domain/usecases/watch_idioms_usecase.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_bloc.dart';
import 'package:idiomer/features/idioms/presentation/bloc/idioms_event.dart';
import 'package:idiomer/features/idioms/presentation/pages/idioms_page.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_card.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_sort_menu.dart';
import 'package:idiomer/shared/widgets/buttons/my_popup_menu.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'idioms_local_datasource_test.dart';

void main() {
  late AppDatabase db;
  late IdiomsRepositoryImpl repository;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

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

  testWidgets(
    'IdiomsPage displays compact borderless MyPopupMenu without item icons under search field and updates idiom order',
    (tester) async {
      final bloc = IdiomsBloc(
        watchIdioms: WatchIdiomsUseCase(repository),
        watchCategories: WatchCategoriesUseCase(repository),
        toggleFavorite: ToggleFavoriteUseCase(repository),
      )..add(const IdiomsStarted());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(value: bloc, child: const IdiomsPage()),
        ),
      );
      await tester.pumpAndSettle();

      final searchFinder = find.byType(MyTextField);
      final menuFinder = find.byType(MyPopupMenu<IdiomSortOption>);
      expect(searchFinder, findsOneWidget);
      expect(menuFinder, findsOneWidget);

      final searchFieldTop = tester.getTopLeft(searchFinder).dy;
      final menuTop = tester.getTopLeft(menuFinder).dy;
      expect(menuTop, greaterThan(searchFieldTop));

      // Compact width (does not take full width).
      expect(
        tester.getSize(menuFinder).width,
        lessThan(tester.getSize(searchFinder).width * 0.7),
      );

      final popupMenuWidget = tester.widget<MyPopupMenu<IdiomSortOption>>(
        menuFinder,
      );
      expect(popupMenuWidget.items.every((item) => item.icon == null), isTrue);

      // Default Most popular (1 is most popular): id 1 (score 1) before id 2 (score 90).
      var cards = tester.widgetList<IdiomCard>(find.byType(IdiomCard)).toList();
      expect(cards.map((c) => c.idiom.id).toList(), [1, 2]);

      await tester.tap(menuFinder);
      await tester.pumpAndSettle();

      expect(find.text('Most popular'), findsNWidgets(2));
      expect(find.text('Least popular'), findsOneWidget);
      expect(find.text('A–Z'), findsOneWidget);
      expect(find.text('Z–A'), findsOneWidget);

      await tester.tap(find.text('Z–A'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      cards = tester.widgetList<IdiomCard>(find.byType(IdiomCard)).toList();
      expect(cards.map((c) => c.idiom.id).toList(), [2, 1]);
    },
  );

  testWidgets(
    'FavoritesPage displays compact MyPopupMenu under search field and updates favorite order',
    (tester) async {
      await repository.setFavorite(1, isFavorite: true);
      await repository.setFavorite(2, isFavorite: true);

      final bloc = FavoritesBloc(
        watchIdioms: WatchIdiomsUseCase(repository),
        watchCategories: WatchCategoriesUseCase(repository),
        toggleFavorite: ToggleFavoriteUseCase(repository),
        clearAllFavorites: ClearAllFavoritesUseCase(repository),
      )..add(const IdiomsStarted());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(value: bloc, child: const FavoritesPage()),
        ),
      );
      await tester.pumpAndSettle();

      final searchFinder = find.byType(MyTextField);
      final menuFinder = find.byType(MyPopupMenu<IdiomSortOption>);
      expect(
        tester.getTopLeft(menuFinder).dy,
        greaterThan(tester.getTopLeft(searchFinder).dy),
      );
      expect(
        tester.getSize(menuFinder).width,
        lessThan(tester.getSize(searchFinder).width * 0.7),
      );

      var cards = tester.widgetList<IdiomCard>(find.byType(IdiomCard)).toList();
      expect(cards.map((c) => c.idiom.id).toList(), [1, 2]);

      await tester.tap(menuFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Least popular'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      cards = tester.widgetList<IdiomCard>(find.byType(IdiomCard)).toList();
      expect(cards.map((c) => c.idiom.id).toList(), [2, 1]);
    },
  );

  testWidgets('IdiomSortMenu renders cleanly in Arabic RTL locale', (
    tester,
  ) async {
    final bloc = IdiomsBloc(
      watchIdioms: WatchIdiomsUseCase(repository),
      watchCategories: WatchCategoriesUseCase(repository),
      toggleFavorite: ToggleFavoriteUseCase(repository),
    )..add(const IdiomsStarted());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: const MaterialTheme().light(),
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(value: bloc, child: const IdiomsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الأكثر شيوعاً'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'IdiomSortMenu scrolls away with list and does not stay attached to floating search on reverse scroll',
    (tester) async {
      for (int i = 3; i <= 25; i++) {
        await db
            .into(db.idioms)
            .insert(
              IdiomsCompanion.insert(id: Value(i), popularityScore: Value(i)),
            );
        await db
            .into(db.idiomTranslations)
            .insert(
              IdiomTranslationsCompanion.insert(
                idiomId: i,
                languageCode: 'en',
                textValue: 'Idiom number $i',
              ),
            );
      }

      final bloc = IdiomsBloc(
        watchIdioms: WatchIdiomsUseCase(repository),
        watchCategories: WatchCategoriesUseCase(repository),
        toggleFavorite: ToggleFavoriteUseCase(repository),
      )..add(const IdiomsStarted());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(value: bloc, child: const IdiomsPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(IdiomSortMenu), findsOneWidget);

      await tester.timedDrag(
        find.byType(CustomScrollView),
        const Offset(0, -450),
        const Duration(milliseconds: 250),
      );
      await tester.pumpAndSettle();

      expect(find.byType(IdiomSortMenu), findsNothing);
      expect(find.byIcon(AppIcons.search), findsNothing);

      await tester.timedDrag(
        find.byType(CustomScrollView),
        const Offset(0, 120),
        const Duration(milliseconds: 250),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.search), findsOneWidget);
      expect(find.byType(IdiomSortMenu), findsNothing);
    },
  );
}
