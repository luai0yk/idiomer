import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_router.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';
import 'package:idiomer/features/home/presentation/cubit/home_cubit.dart';
import 'package:idiomer/features/home/presentation/pages/home_page.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_daily_content_usecase.dart';
import 'package:idiomer/features/home/presentation/widgets/home_content_types_section.dart';
import 'package:idiomer/features/home/presentation/widgets/home_flashcards_section.dart';
import 'package:idiomer/features/home/presentation/widgets/home_quiz_card.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:idiomer/features/quiz/domain/usecases/watch_quiz_stats_usecase.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/shared/widgets/appbars/explore_header.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/chips/animated_chip.dart';
import 'package:idiomer/shared/widgets/content/content_filter_sheet.dart';
import 'package:idiomer/shared/widgets/misc/my_bottom_navigation_bar.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubContentRepository implements ContentRepository {
  final List<CategoryEntity> categories;

  _StubContentRepository({required this.categories});

  @override
  Stream<ContentDetailEntity?> watchDailyContent({DateTime? date}) =>
      Stream.value(null);

  @override
  Stream<List<CategoryEntity>> watchCategories() => Stream.value(categories);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFlashcardsRepository implements FlashcardsRepository {
  final List<FlashcardGroupEntity> groups;

  _StubFlashcardsRepository(this.groups);

  @override
  Stream<List<FlashcardGroupEntity>> watchGroups() => Stream.value(groups);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubQuizRepository implements QuizRepository {
  @override
  Stream<QuizStatsEntity> watchQuizStats() =>
      Stream.value(const QuizStatsEntity());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

  Widget buildHome(HomeCubit cubit) {
    return MaterialApp(
      theme: const MaterialTheme().light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider(create: (_) => cubit, child: const HomePage()),
    );
  }

  const categories = [
    CategoryEntity(
      id: 2,
      displayOrder: 1,
      englishName: 'Business',
      arabicName: 'الأعمال',
    ),
    CategoryEntity(
      id: 1,
      displayOrder: 2,
      englishName: 'Daily Life',
      arabicName: 'الحياة اليومية',
    ),
  ];

  testWidgets(
    'HomePage hides Continue Studying when no studyable decks exist and renders only the 5 type cards without counts',
    (tester) async {
      final contentRepo = _StubContentRepository(categories: categories);
      final flashcardsRepo = _StubFlashcardsRepository([
        FlashcardGroupEntity(
          id: 1,
          name: 'Empty Deck',
          contentCount: 0,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      ]);
      final cubit = HomeCubit(
        watchDailyContent: WatchDailyContentUseCase(contentRepo),
        watchQuizStats: WatchQuizStatsUseCase(_StubQuizRepository()),
        watchFlashcardGroups: WatchFlashcardGroupsUseCase(flashcardsRepo),
        watchCategories: WatchCategoriesUseCase(contentRepo),
        toggleFavorite: ToggleFavoriteUseCase(contentRepo),
      )..watchHome();

      await tester.pumpWidget(buildHome(cubit));
      await tester.pump();
      await tester.pump();

      expect(find.byType(HomeFlashcardsSection), findsNothing);
      expect(find.text('Flashcards'), findsNothing);
      expect(find.byType(HomeContentTypesSection), findsOneWidget);
      expect(find.text('Browse Idioms'), findsNothing);
      expect(find.text('View All'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(HomeContentTypesSection),
          matching: find.byType(AnimatedChip),
        ),
        findsNothing,
      );
      // Only 5 arrow icons exist inside HomeContentTypesSection (no leading badges).
      expect(
        find.descendant(
          of: find.byType(HomeContentTypesSection),
          matching: find.byType(MyIcon),
        ),
        findsNWidgets(5),
      );
      expect(find.text('Idioms'), findsOneWidget);
      expect(find.text('Expressions'), findsOneWidget);
      expect(find.text('Slang'), findsOneWidget);
      expect(find.text('Proverbs'), findsOneWidget);
      expect(find.text('Sayings'), findsOneWidget);
      expect(find.text('US'), findsNothing);
      expect(find.text('UK'), findsNothing);
      expect(find.text('Business'), findsNothing);
      expect(find.text('Daily Life'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(HomeContentTypesSection),
          matching: find.textContaining('idioms'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'HomePage displays Continue Studying decks when studyable groups are available',
    (tester) async {
      final contentRepo = _StubContentRepository(categories: categories);
      final flashcardsRepo = _StubFlashcardsRepository([
        FlashcardGroupEntity(
          id: 1,
          name: 'Travel Idioms',
          contentCount: 5,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
        FlashcardGroupEntity(
          id: 2,
          name: 'Empty Deck',
          contentCount: 0,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        ),
      ]);
      final cubit = HomeCubit(
        watchDailyContent: WatchDailyContentUseCase(contentRepo),
        watchQuizStats: WatchQuizStatsUseCase(_StubQuizRepository()),
        watchFlashcardGroups: WatchFlashcardGroupsUseCase(flashcardsRepo),
        watchCategories: WatchCategoriesUseCase(contentRepo),
        toggleFavorite: ToggleFavoriteUseCase(contentRepo),
      )..watchHome();

      await tester.pumpWidget(buildHome(cubit));
      await tester.pump();
      await tester.pump();

      expect(find.byType(HomeFlashcardsSection), findsOneWidget);
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('Travel Idioms'), findsOneWidget);
      expect(find.text('5 Flashcards'), findsOneWidget);
      expect(find.text('Empty Deck'), findsNothing);

      final quizBottom = tester.getBottomLeft(find.byType(HomeQuizCard)).dy;
      final categoriesTop = tester
          .getTopLeft(find.byType(HomeContentTypesSection))
          .dy;
      final categoriesBottom = tester
          .getBottomLeft(find.byType(HomeContentTypesSection))
          .dy;
      final flashcardsTop = tester
          .getTopLeft(find.byType(HomeFlashcardsSection))
          .dy;
      expect(categoriesTop, greaterThan(quizBottom));
      expect(flashcardsTop, greaterThan(categoriesBottom));
    },
  );

  test('AppRouter configures Flashcards as the 3rd shell branch', () {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.dbSetup);
    addTearDown(router.dispose);

    final shellRoute = router.configuration.routes
        .whereType<StatefulShellRoute>()
        .single;
    final branchPaths = shellRoute.branches
        .map((b) => (b.routes.first as GoRoute).path)
        .toList();

    expect(branchPaths, [
      AppRoutes.home,
      AppRoutes.explore,
      AppRoutes.flashcards,
      AppRoutes.favorites,
    ]);
    expect(MyBottomNavigationBar, isNotNull);
  });

  testWidgets(
    'HomeContentTypesSection renders plural labels in Arabic and triggers onTapType',
    (tester) async {
      ContentType? tappedType;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: HomeContentTypesSection(
              onTapType: (type) => tappedType = type,
            ),
          ),
        ),
      );

      expect(find.text('مصطلحات'), findsOneWidget);
      expect(find.text('عبارات'), findsOneWidget);
      expect(find.text('عامية'), findsOneWidget);
      expect(find.text('أمثال'), findsOneWidget);
      expect(find.text('أقوال'), findsOneWidget);
      expect(find.byType(MyIcon), findsNWidgets(5));

      final idiomsCardRect = tester.getRect(
        find
            .ancestor(of: find.text('مصطلحات'), matching: find.byType(MyCard))
            .first,
      );
      final sayingsCardRect = tester.getRect(
        find.ancestor(of: find.text('أقوال'), matching: find.byType(MyCard)).first,
      );
      final sectionWidth = tester
          .getSize(find.byType(HomeContentTypesSection))
          .width;
      expect(sayingsCardRect.width, greaterThan(idiomsCardRect.width * 1.8));
      expect(sayingsCardRect.width, closeTo(sectionWidth, 48));

      await tester.tap(find.text('أمثال'));
      await tester.pump();
      expect(tappedType, ContentType.proverb);
    },
  );

  testWidgets(
    'ExploreFixedHeader stays fixed above CustomScrollView while ExploreSearchHeader floats below it and shows filter count badge',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      int filterCount = 2;

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(padding: const EdgeInsets.only(top: 44)),
                child: StatefulBuilder(
                  builder: (context, setState) {
                    return Scaffold(
                      body: Column(
                        children: [
                          const ExploreFixedHeader(title: 'Explore'),
                          Expanded(
                            child: CustomScrollView(
                              slivers: [
                                ExploreSearchHeader(
                                  searchController: controller,
                                  onSearchChanged: (_) {},
                                  hasFilters: true,
                                  activeFilterCount: filterCount,
                                  onOpenFilterSheet: () =>
                                      setState(() => filterCount = 0),
                                ),
                                SliverList.builder(
                                  itemCount: 30,
                                  itemBuilder: (context, index) => SizedBox(
                                    height: 60,
                                    child: Text('Item $index'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('2'), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.filter));
      await tester.pumpAndSettle();

      expect(filterCount, 0);
      expect(find.text('2'), findsNothing);

      // Scroll down: fixed header remains visible while floating search bar scrolls out.
      await tester.timedDrag(
        find.byType(CustomScrollView),
        const Offset(0, -300),
        const Duration(milliseconds: 200),
      );
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      // Scroll back slightly: floating search bar reappears below fixed header (never behind it).
      await tester.timedDrag(
        find.byType(CustomScrollView),
        const Offset(0, 120),
        const Duration(milliseconds: 200),
      );
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(TextField)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byType(ExploreFixedHeader)).dy,
        ),
      );
    },
  );

  testWidgets(
    'ScrollUnderHeaderColumn adds bottom border to MyGradientHeader when scrolled',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ScrollUnderHeaderColumn(
              headerBuilder: (context, showBottomBorder) => MyGradientHeader(
                title: 'Flashcards',
                showBottomBorder: showBottomBorder,
              ),
              body: ListView.builder(
                itemCount: 30,
                itemBuilder: (context, index) =>
                    SizedBox(height: 60, child: Text('Row $index')),
              ),
            ),
          ),
        ),
      );

      AnimatedOpacity headerBorderOpacity() {
        return tester.widget<AnimatedOpacity>(
          find.descendant(
            of: find.byType(MyGradientHeader),
            matching: find.byType(AnimatedOpacity),
          ),
        );
      }

      expect(headerBorderOpacity().opacity, 0.0);

      await tester.drag(find.byType(ListView), const Offset(0, -150));
      await tester.pumpAndSettle();

      expect(headerBorderOpacity().opacity, 1.0);
    },
  );

  testWidgets(
    'MyGradientHeader updates in sync with MaterialApp theme transition',
    (tester) async {
      final lightTheme = const MaterialTheme().light();
      final darkTheme = const MaterialTheme().dark();
      final themeMode = ValueNotifier<ThemeMode>(ThemeMode.light);
      addTearDown(themeMode.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<ThemeMode>(
          valueListenable: themeMode,
          builder: (context, mode, _) {
            return MaterialApp(
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: mode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: MyGradientHeader(title: 'Settings', withLeading: true),
              ),
            );
          },
        ),
      );

      LinearGradient headerGradient() {
        final box = tester.widget<DecoratedBox>(
          find
              .descendant(
                of: find.byType(MyGradientHeader),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final decoration = box.decoration as BoxDecoration;
        return decoration.gradient! as LinearGradient;
      }

      expect(headerGradient().colors.last, lightTheme.colorScheme.surface);

      themeMode.value = ThemeMode.dark;
      await tester.pump();
      await tester.pump(kThemeAnimationDuration ~/ 2);

      final scaffoldContext = tester.element(find.byType(Scaffold));
      expect(
        headerGradient().colors.last,
        Theme.of(scaffoldContext).colorScheme.surface,
      );

      await tester.pump(kThemeAnimationDuration ~/ 2);
      expect(headerGradient().colors.last, darkTheme.colorScheme.surface);
    },
  );

  testWidgets(
    'HomePage first-time quiz starts a random quiz directly for quick start',
    (tester) async {
      final contentRepo = _StubContentRepository(categories: categories);
      final flashcardsRepo = _StubFlashcardsRepository(const []);
      final cubit = HomeCubit(
        watchDailyContent: WatchDailyContentUseCase(contentRepo),
        watchQuizStats: WatchQuizStatsUseCase(_StubQuizRepository()),
        watchFlashcardGroups: WatchFlashcardGroupsUseCase(flashcardsRepo),
        watchCategories: WatchCategoriesUseCase(contentRepo),
        toggleFavorite: ToggleFavoriteUseCase(contentRepo),
      )..watchHome();

      QuizSessionArgs? capturedArgs;
      var sessionVisited = false;
      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.home,
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (_, _) =>
                BlocProvider.value(value: cubit, child: const HomePage()),
          ),
          GoRoute(
            path: AppRoutes.quizSession,
            builder: (_, state) {
              sessionVisited = true;
              capturedArgs = state.extra as QuizSessionArgs?;
              return const Scaffold(body: Text('Session Target'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quick Quiz'));
      await tester.pumpAndSettle();

      expect(find.byType(ContentFilterSheet), findsNothing);
      expect(sessionVisited, isTrue);
      expect(find.text('Session Target'), findsOneWidget);
      expect(capturedArgs, isNull);
    },
  );
}
