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
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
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
import 'package:idiomer/features/idioms/presentation/widgets/explore_header.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_card.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_filter_bar.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_filter_sheet.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_sort_menu.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_popup_menu.dart';
import 'package:idiomer/shared/widgets/chips/animated_chip.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';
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

  testWidgets(
    'IdiomsPage filters via IdiomFilterSheet, shows count badge on filter icon, and renders removable filter chips next to sort menu',
    (tester) async {
      final bloc = IdiomsBloc(
        watchIdioms: WatchIdiomsUseCase(repository),
        watchCategories: WatchCategoriesUseCase(repository),
        toggleFavorite: ToggleFavoriteUseCase(repository),
      )..add(const IdiomsStarted());
      addTearDown(bloc.close);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(value: bloc, child: const IdiomsPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(IdiomCard), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byType(IdiomFilterBar),
          matching: find.byType(AnimatedChip),
        ),
        findsNothing,
      );

      // Open IdiomFilterSheet and verify Type, Region, and Wrap Categories sections.
      await tester.tap(find.byIcon(AppIcons.filter));
      await tester.pumpAndSettle();

      expect(find.byType(IdiomFilterSheet), findsOneWidget);
      expect(find.text('Filter Idioms'), findsOneWidget);
      expect(find.text('Type'), findsOneWidget);
      expect(find.text('Region'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(IdiomFilterSheet),
          matching: find.byType(GridView),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(IdiomFilterSheet),
          matching: find.byType(MyTextField),
        ),
        findsNothing,
      );
      final sheetWidget = tester.widget<MyBottomSheet>(
        find.byType(MyBottomSheet),
      );
      expect(sheetWidget.openWithMaxHeight, isFalse);

      // Select Slang + US inside the sheet; nothing applies until Apply is tapped.
      await tester.tap(
        find.descendant(
          of: find.byType(IdiomFilterSheet),
          matching: find.text('Slang'),
        ),
      );
      await tester.tap(
        find.descendant(
          of: find.byType(IdiomFilterSheet),
          matching: find.text('US'),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(bloc.state.selectedType, isNull);
      expect(bloc.state.selectedRegion, isNull);
      expect(find.byType(IdiomCard), findsNWidgets(2));

      // Clear button renders as MyButton and only resets local state before Apply.
      final clearBtn = tester.widget<MyButton>(
        find.ancestor(
          of: find.text('Clear'),
          matching: find.byType(MyButton),
        ),
      );
      expect(clearBtn.isDisabled, isFalse);

      await tester.tap(find.text('Apply'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      // Badge count 2 appears on filter icon inside search field (not chips inside TextField).
      expect(
        find.descendant(
          of: find.byType(ExploreSearchHeader),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(ExploreSearchHeader),
          matching: find.byType(AnimatedChip),
        ),
        findsNothing,
      );

      // Small removable chips appear in horizontal scrollable list next to IdiomSortMenu.
      expect(
        find.descendant(
          of: find.byType(IdiomFilterBar),
          matching: find.byType(AnimatedChip),
        ),
        findsNWidgets(2),
      );
      expect(
        find.descendant(
          of: find.byType(IdiomFilterBar),
          matching: find.text('Slang'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(IdiomFilterBar),
          matching: find.text('US'),
        ),
        findsOneWidget,
      );

      var cards = tester.widgetList<IdiomCard>(find.byType(IdiomCard)).toList();
      expect(cards.map((c) => c.idiom.id).toList(), [2]);

      // Tap the Slang chip next to sort menu to remove it; US remains and badge updates to 1.
      await tester.tap(
        find.descendant(
          of: find.byType(IdiomFilterBar),
          matching: find.text('Slang'),
        ),
      );
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(ExploreSearchHeader),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(IdiomFilterBar),
          matching: find.byType(AnimatedChip),
        ),
        findsOneWidget,
      );

      // Reopen sheet, tap Clear filters then close without tapping Apply -> US filter remains.
      await tester.tap(find.byIcon(AppIcons.filter));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(bloc.state.selectedRegion, isNotNull);

      await tester.tap(
        find.descendant(
          of: find.byType(MyBottomSheet),
          matching: find.byIcon(AppIcons.close),
        ),
      );
      await tester.pumpAndSettle();
      expect(bloc.state.selectedRegion, isNotNull);

      // Reopen sheet, tap Clear Filters then tap Apply -> filter clears.
      await tester.tap(find.byIcon(AppIcons.filter));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(bloc.state.activeFilterCount, 0);
    },
  );
}
