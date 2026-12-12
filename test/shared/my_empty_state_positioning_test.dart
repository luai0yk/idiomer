import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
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
import 'package:idiomer/features/content/presentation/bloc/content_bloc.dart';
import 'package:idiomer/features/content/presentation/bloc/content_event.dart';
import 'package:idiomer/features/content/presentation/pages/explore_page.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/favorites/presentation/pages/favorites_page.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:idiomer/features/flashcards/domain/usecases/clear_all_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/create_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/delete_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/rename_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:idiomer/features/flashcards/presentation/pages/flashcards_page.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcards_header.dart';
import 'package:idiomer/shared/widgets/content/content_filter_bar.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:idiomer/shared/widgets/misc/my_bottom_navigation_bar.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubContentRepository implements ContentRepository {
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
  }) => Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFlashcardsRepository implements FlashcardsRepository {
  @override
  Stream<List<FlashcardGroupEntity>> watchGroups() => Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrapInShell({required Widget child}) {
  return MaterialApp(
    theme: const MaterialTheme().light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: MyBottomNavigationBar(
        padding: const EdgeInsets.all(8),
        withBlur: false,
        itemOrientation: MyBottomNavigationBarItemOrientation.horizontal,
        displayMode: MyBottomNavigationBarDisplayMode.showSelectedTitle,
        itemAnimation: MyBottomNavigationBarAnimation.slide,
        items: const [
          MyBottomNavigationBarItem(
            title: 'Home',
            icon: Icon(AppIcons.home),
          ),
          MyBottomNavigationBarItem(
            title: 'Explore',
            icon: Icon(AppIcons.content),
          ),
          MyBottomNavigationBarItem(
            title: 'Flashcards',
            icon: Icon(AppIcons.flashcards),
          ),
          MyBottomNavigationBarItem(
            title: 'Favorites',
            icon: Icon(AppIcons.favorite),
          ),
        ],
        currentIndex: 1,
        onItemSelected: (_) {},
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

  testWidgets(
    'MyEmptyState keeps icon vertically aligned with and without an action button',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Row(
              children: [
                const Expanded(
                  child: Center(
                    child: MyEmptyState(
                      key: ValueKey('without_action'),
                      icon: AppIcons.favorite,
                      title: 'No Favorites',
                      subtitle: 'Save items to find them quickly.',
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: MyEmptyState(
                      key: const ValueKey('with_action'),
                      icon: AppIcons.searchOff,
                      title: 'No Results',
                      subtitle: 'Try adjusting search terms.',
                      actionText: 'Clear',
                      onAction: () {},
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final withoutIconY = tester
          .getTopLeft(
            find.descendant(
              of: find.byKey(const ValueKey('without_action')),
              matching: find.byType(MyIcon),
            ),
          )
          .dy;
      final withIconY = tester
          .getTopLeft(
            find.descendant(
              of: find.byKey(const ValueKey('with_action')),
              matching: find.byType(MyIcon),
            ),
          )
          .dy;

      expect(withoutIconY, closeTo(withIconY, 0.5));
    },
  );

  testWidgets(
    'Explore, Flashcards, and Favorites empty states each center in their own visible body area',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final contentRepo = _StubContentRepository();
      final exploreBloc = ContentBloc(
        watchContents: WatchContentsUseCase(contentRepo),
        watchCategories: WatchCategoriesUseCase(contentRepo),
        toggleFavorite: ToggleFavoriteUseCase(contentRepo),
      )..add(const ContentStarted());
      addTearDown(exploreBloc.close);

      await tester.pumpWidget(
        _wrapInShell(
          child: BlocProvider.value(
            value: exploreBloc,
            child: const ExplorePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Trigger filtered empty state ("Clear" action button).
      await tester.enterText(find.byType(MyTextField), 'zzz');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      final exploreFilterBottom = tester
          .getBottomLeft(find.byType(ContentFilterBar))
          .dy;
      final navBarTop = tester
          .getTopLeft(find.byType(MyBottomNavigationBar))
          .dy;
      final exploreEmptyRect = tester.getRect(
        find.descendant(
          of: find.byType(ExplorePage),
          matching: find.byType(MyEmptyState),
        ),
      );
      final exploreIconY = tester
          .getTopLeft(
            find.descendant(
              of: find.byType(MyEmptyState),
              matching: find.byType(MyIcon),
            ),
          )
          .dy;

      // Explore empty state is centered between ContentFilterBar and BottomNavBar.
      final exploreExpectedCenter = (exploreFilterBottom + navBarTop) / 2;
      expect(
        exploreEmptyRect.center.dy,
        closeTo(exploreExpectedCenter, 2.0),
      );

      // Flashcards empty state ("Create Group" action button).
      final flashcardsRepo = _StubFlashcardsRepository();
      final flashcardsCubit = FlashcardsCubit(
        watchGroups: WatchFlashcardGroupsUseCase(flashcardsRepo),
        createGroup: CreateFlashcardGroupUseCase(flashcardsRepo),
        renameGroup: RenameFlashcardGroupUseCase(flashcardsRepo),
        deleteGroup: DeleteFlashcardGroupUseCase(flashcardsRepo),
        clearAllGroups: ClearAllFlashcardGroupsUseCase(flashcardsRepo),
      )..watchAll();
      addTearDown(flashcardsCubit.close);

      await tester.pumpWidget(
        _wrapInShell(
          child: BlocProvider.value(
            value: flashcardsCubit,
            child: const FlashcardsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final flashcardsHeaderBottom = tester
          .getBottomLeft(find.byType(FlashcardsHeader))
          .dy;
      final flashcardsEmptyRect = tester.getRect(
        find.descendant(
          of: find.byType(FlashcardsPage),
          matching: find.byType(MyEmptyState),
        ),
      );
      final flashcardsExpectedCenter = (flashcardsHeaderBottom + navBarTop) / 2;
      expect(
        flashcardsEmptyRect.center.dy,
        closeTo(flashcardsExpectedCenter, 2.0),
      );

      // Landscape check on Flashcards empty state (must not overflow).
      tester.view.physicalSize = const Size(800, 360);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(400, 800);

      // Favorites empty state (no action button).
      final favoritesBloc = FavoritesBloc(
        watchContents: WatchContentsUseCase(contentRepo),
        watchCategories: WatchCategoriesUseCase(contentRepo),
        toggleFavorite: ToggleFavoriteUseCase(contentRepo),
        clearAllFavorites: ClearAllFavoritesUseCase(contentRepo),
      )..add(const ContentStarted());
      addTearDown(favoritesBloc.close);

      await tester.pumpWidget(
        _wrapInShell(
          child: BlocProvider.value(
            value: favoritesBloc,
            child: const FavoritesPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final favoritesIconY = tester
          .getTopLeft(
            find.descendant(
              of: find.byType(MyEmptyState),
              matching: find.byType(MyIcon),
            ),
          )
          .dy;

      // Favorites and Explore share the same header/search/filter chrome, so
      // their icon stays vertically aligned regardless of the Clear button.
      expect((exploreIconY - favoritesIconY).abs(), lessThanOrEqualTo(2.0));
    },
  );
}
