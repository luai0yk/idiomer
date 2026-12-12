import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/routes/app_router.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/core/services/cash/cash_keys.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/features/content/presentation/bloc/content_bloc.dart';
import 'package:idiomer/features/content/presentation/bloc/content_state.dart';
import 'package:idiomer/features/content/presentation/pages/content_detail_page.dart';
import 'package:idiomer/features/content/presentation/pages/explore_page.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/domain/repositories/db_setup_repository.dart';
import 'package:idiomer/features/db_setup/domain/usecases/check_database_ready_usecase.dart';
import 'package:idiomer/features/db_setup/presentation/pages/db_setup_page.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/favorites/presentation/pages/favorites_page.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_state.dart';
import 'package:idiomer/features/flashcards/presentation/pages/flashcard_study_page.dart';
import 'package:idiomer/features/flashcards/presentation/pages/flashcards_page.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_back_card.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_front_card.dart';
import 'package:idiomer/features/home/presentation/cubit/home_cubit.dart';
import 'package:idiomer/features/home/presentation/cubit/home_state.dart';
import 'package:idiomer/features/home/presentation/pages/home_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_overview_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_review_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_option_card.dart';
import 'package:idiomer/features/settings/presentation/pages/settings_page.dart';
import 'package:idiomer/main.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_floating_button.dart';
import 'package:idiomer/shared/widgets/content/content_filter_sheet.dart';
import 'package:idiomer/shared/widgets/content/content_share_card.dart';
import 'package:idiomer/shared/widgets/content/content_share_sheet.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:idiomer/shared/widgets/misc/my_bottom_navigation_bar.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/quiz/quiz_test.dart';

class _FakeDbSetupRepository implements DbSetupRepository {
  final Stream<DbSetupProgress> Function() onInitialize;
  final Future<bool> Function()? onCheckReady;

  _FakeDbSetupRepository(this.onInitialize, {this.onCheckReady});

  @override
  Future<bool> isDatabaseReady() => onCheckReady?.call() ?? Future.value(false);

  @override
  Stream<DbSetupProgress> initializeDatabase() => onInitialize();
}

void main() {
  late AppDatabase testDb;

  const ttsChannel = MethodChannel('flutter_tts');

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ttsChannel, (call) async {
          if (call.method == 'getVoices') return <Object?>[];
          return 1;
        });
    testDb = AppDatabase(NativeDatabase.memory());
    await seedQuizIdioms(testDb, total: 10);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(ttsChannel, null);
    await sl.reset();
  });

  testWidgets(
    'resolveInitialLocation skips DbSetupPage and opens default tab when DB is already ready',
    (WidgetTester tester) async {
      final fakeRepo = _FakeDbSetupRepository(
        () => const Stream.empty(),
        onCheckReady: () async => true,
      );
      await initDependencies(database: testDb, dbSetupRepository: fakeRepo);
      await CashService.instance.setString(CashKeys.defaultTab, 'flashcards');

      final initialLocation = await resolveInitialLocation(
        checkDatabaseReady: sl<CheckDatabaseReadyUseCase>(),
      );
      expect(initialLocation, AppRoutes.flashcards);

      await tester.pumpWidget(MyApp(initialLocation: initialLocation));
      await tester.pumpAndSettle();

      expect(find.byType(DbSetupPage), findsNothing);
      expect(find.byType(FlashcardsPage), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final resetFuture = sl.reset();
      await tester.pump(const Duration(milliseconds: 50));
      await resetFuture;
    },
  );

  test(
    'resolveInitialLocation falls back to DbSetup when DB is missing or check throws',
    () async {
      SharedPreferences.setMockInitialValues({});
      await CashService.instance.init();

      final notReadyRepo = _FakeDbSetupRepository(
        () => const Stream.empty(),
        onCheckReady: () async => false,
      );
      expect(
        await resolveInitialLocation(
          checkDatabaseReady: CheckDatabaseReadyUseCase(notReadyRepo),
        ),
        AppRoutes.dbSetup,
      );

      final throwingRepo = _FakeDbSetupRepository(
        () => const Stream.empty(),
        onCheckReady: () async => throw StateError('boom'),
      );
      expect(
        await resolveInitialLocation(
          checkDatabaseReady: CheckDatabaseReadyUseCase(throwingRepo),
        ),
        AppRoutes.dbSetup,
      );
    },
  );

  testWidgets(
    'DbSetupPage shows error retry and navigates to Home tab when ready',
    (WidgetTester tester) async {
      var attempt = 0;
      final fakeRepo = _FakeDbSetupRepository(() async* {
        attempt++;
        yield const DbSetupProgress.checking();
        if (attempt == 1) {
          yield const DbSetupProgress.error(
            errorType: DbSetupErrorType.extractionFailed,
          );
        } else {
          yield const DbSetupProgress.ready();
        }
      });

      await initDependencies(database: testDb, dbSetupRepository: fakeRepo);

      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.byType(DbSetupPage), findsOneWidget);
      expect(find.text('Extraction Failed'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.ensureVisible(find.text('Try Again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try Again'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.text('Daily Pick'), findsOneWidget);
      expect(find.text('Quick Quiz'), findsOneWidget);
      // Daily card shows idiom and translation without Meaning or Example panels.
      expect(find.text('Meaning'), findsNothing);
      expect(find.text('Example'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final resetFuture = sl.reset();
      await tester.pump(const Duration(milliseconds: 50));
      await resetFuture;
    },
  );

  testWidgets(
    '4-tab bottom nav, Home quiz first-time flow -> overview, Settings from Home, Explore bottom sheet filter, and Flashcards flow',
    (WidgetTester tester) async {
      final fakeRepo = _FakeDbSetupRepository(
        () => const Stream.empty(),
        onCheckReady: () async => false,
      );
      await initDependencies(database: testDb, dbSetupRepository: fakeRepo);

      final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MyApp(router: router));
      await tester.pumpAndSettle();

      // Verify exactly 4 bottom navigation destinations: Home, Explore, Flashcards, Favorites.
      final navBar = tester.widget<MyBottomNavigationBar>(
        find.byType(MyBottomNavigationBar),
      );
      expect(navBar.items.map((i) => i.title).toList(), [
        'Home',
        'Explore',
        'Flashcards',
        'Favorites',
      ]);

      // Settings is accessible from the Home header.
      await tester.tap(find.byIcon(AppIcons.settings));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(find.text('Dark'), findsNWidgets(2));

      await tester.tap(
        find.byIcon(
          AppIcons.arrowBack(tester.element(find.byType(SettingsPage))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);

      // First-time quiz tap starts QuizSessionPage directly instead of QuizOverviewPage.
      await tester.tap(find.text('Quick Quiz'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizSessionPage), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('Question 1 of 8'), findsOneWidget);
      expect(
        find.text('Which option matches this definition?'),
        findsOneWidget,
      );

      // Answer all 8 questions (auto-advancing between slides), then submit.
      expect(find.text('Submit Quiz'), findsNothing);
      for (int i = 0; i < 8; i++) {
        await tester.tap(find.byType(QuizOptionCard).first);
        await tester.pump();
        await tester.pump(AppDurations.fast + const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
      }
      final submitButton = find.widgetWithText(MyButton, 'Submit Quiz');
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuizReviewPage), findsOneWidget);
      expect(find.text('Your Score'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      await tester.tap(
        find.byIcon(
          AppIcons.arrowBack(tester.element(find.byType(QuizReviewPage))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);

      // Subsequent tap on Home Quiz Card now opens QuizOverviewPage.
      await tester.tap(find.text('Quick Quiz'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(QuizOverviewPage), findsOneWidget);
      expect(find.text('Total Quizzes'), findsOneWidget);
      expect(find.text('Average Score'), findsOneWidget);
      expect(find.textContaining('out of 8 in'), findsOneWidget);

      // Tapping a taken exam opens read-only QuizReviewPage.
      await tester.tap(find.textContaining('out of 8 in').first);
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(QuizReviewPage), findsOneWidget);
      expect(find.text('Your Score'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('Submit Quiz'), findsNothing);

      await tester.tap(
        find.byIcon(
          AppIcons.arrowBack(tester.element(find.byType(QuizReviewPage))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(QuizOverviewPage), findsOneWidget);

      await tester.tap(
        find.byIcon(
          AppIcons.arrowBack(tester.element(find.byType(QuizOverviewPage))),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(HomePage), findsOneWidget);

      // Verify Favorites tab disables search & hides clear button when empty.
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesPage), findsOneWidget);
      final emptyFavSearchFinder = find.descendant(
        of: find.byType(FavoritesPage),
        matching: find.byWidgetPredicate((w) => w is MyTextField && w.isSearch),
      );
      expect(emptyFavSearchFinder, findsOneWidget);
      expect(tester.widget<MyTextField>(emptyFavSearchFinder).enabled, isFalse);
      expect(
        find.descendant(
          of: find.byType(FavoritesPage),
          matching: find.byIcon(AppIcons.clear),
        ),
        findsNothing,
      );

      // Verify Flashcards tab hides floating & clear buttons when empty.
      await tester.tap(find.text('Flashcards'));
      await tester.pumpAndSettle();
      expect(find.byType(FlashcardsPage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FlashcardsPage),
          matching: find.byType(MyFloatingButton),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byType(FlashcardsPage),
          matching: find.byIcon(AppIcons.clear),
        ),
        findsNothing,
      );

      // Switch to Explore tab and verify settings button + filter button inside search field.
      await tester.tap(find.text('Explore'));
      await tester.pumpAndSettle();
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ExplorePage),
          matching: find.byIcon(AppIcons.settings),
        ),
        findsOneWidget,
      );
      expect(find.text('Break the ice'), findsOneWidget);
      expect(find.text('Call it a day'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.filter));
      await tester.pumpAndSettle();
      expect(find.byType(ContentFilterSheet), findsOneWidget);
      expect(find.text('Filter'), findsOneWidget);
      await tester.tap(find.text('Business'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Call it a day'), findsOneWidget);
      expect(find.text('Break the ice'), findsNothing);

      // Clear category filter via 'All' in the filter sheet.
      await tester.tap(find.byIcon(AppIcons.filter));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(find.text('Break the ice'), findsOneWidget);

      // Open Idiom Details, toggle favorite, save to flashcard group, and open share sheet.
      await tester.tap(find.text('Break the ice'));
      await tester.pumpAndSettle();
      expect(find.byType(ContentDetailPage), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.favorite));
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.favoriteFilled), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.flashcards));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Saved to "Daily Life"'), findsOneWidget);
      expect(find.text('Change'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.share));
      await tester.pumpAndSettle();
      expect(find.byType(ContentShareSheet), findsOneWidget);
      expect(find.byType(ContentShareCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ContentShareCard),
          matching: find.byIcon(AppIcons.quoteUp),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(ContentShareCard),
          matching: find.byIcon(AppIcons.quoteDown),
        ),
        findsOneWidget,
      );
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Save Image'), findsOneWidget);
      expect(find.text('Share Image'), findsOneWidget);
      expect(find.text('Share Text'), findsOneWidget);
      expect(find.text('Other'), findsNothing);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byIcon(
          AppIcons.arrowBack(tester.element(find.byType(ContentDetailPage))),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Favorites tab shows search, filter icon, and clear button when non-empty.
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();
      expect(find.byType(FavoritesPage), findsOneWidget);
      expect(find.text('Break the ice'), findsOneWidget);
      final favSearchFinder = find.descendant(
        of: find.byType(FavoritesPage),
        matching: find.byWidgetPredicate((w) => w is MyTextField && w.isSearch),
      );
      expect(favSearchFinder, findsOneWidget);
      expect(tester.widget<MyTextField>(favSearchFinder).enabled, isTrue);
      expect(
        find.descendant(
          of: find.byType(FavoritesPage),
          matching: find.byIcon(AppIcons.filter),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(FavoritesPage),
          matching: find.byIcon(AppIcons.clear),
        ),
        findsOneWidget,
      );

      // Verify Flashcards tab shows auto-created 'Daily Life' group, clear, and floating button.
      await tester.tap(find.text('Flashcards'));
      await tester.pumpAndSettle();
      expect(find.byType(FlashcardsPage), findsOneWidget);
      expect(find.text('Daily Life'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FlashcardsPage),
          matching: find.byType(MyFloatingButton),
        ),
        findsOneWidget,
      );
      final fabRect = tester.getRect(find.byType(MyFloatingButton));
      final navBarRect = tester.getRect(find.byType(MyBottomNavigationBar));
      expect(fabRect.bottom, lessThanOrEqualTo(navBarRect.top));
      expect(
        find.descendant(
          of: find.byType(FlashcardsPage),
          matching: find.byIcon(AppIcons.clear),
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Daily Life'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FlashcardStudyPage), findsOneWidget);
      expect(find.text('Break the ice'), findsOneWidget);
      expect(find.text('Flip Card'), findsNothing);
      final frontSize = tester.getSize(find.byType(FlashcardFrontCard));

      // Tap the card to flip it and verify front/back share the same height.
      await tester.tap(find.text('Break the ice'));
      await tester.pumpAndSettle();
      expect(find.text('يكسر الجليد'), findsOneWidget);
      final backSize = tester.getSize(find.byType(FlashcardBackCard));
      expect(backSize.height, frontSize.height);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final resetFuture = sl.reset();
      await tester.pump(const Duration(milliseconds: 50));
      await resetFuture;
    },
  );

  testWidgets(
    'AppShellPage supports horizontal swiping across Home, Explore, Flashcards, and Favorites',
    (WidgetTester tester) async {
      final fakeRepo = _FakeDbSetupRepository(
        () => const Stream.empty(),
        onCheckReady: () async => false,
      );
      await initDependencies(database: testDb, dbSetupRepository: fakeRepo);

      final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MyApp(router: router));
      await tester.pumpAndSettle();

      int currentNavIndex() => tester
          .widget<MyBottomNavigationBar>(find.byType(MyBottomNavigationBar))
          .currentIndex;

      expect(currentNavIndex(), 0);
      expect(find.byType(HomePage), findsOneWidget);

      // Swipe Home -> Explore
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(currentNavIndex(), 1);
      expect(find.byType(ExplorePage), findsOneWidget);

      // Swipe Explore -> Flashcards
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(currentNavIndex(), 2);
      expect(find.byType(FlashcardsPage), findsOneWidget);

      // Swipe Flashcards -> Favorites
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(currentNavIndex(), 3);
      expect(find.byType(FavoritesPage), findsOneWidget);

      // Swipe back Favorites -> Flashcards
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      expect(currentNavIndex(), 2);
      expect(find.byType(FlashcardsPage), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final resetFuture = sl.reset();
      await tester.pump(const Duration(milliseconds: 50));
      await resetFuture;
    },
  );

  testWidgets(
    'preloadMainTabData loads Home, Explore, Flashcards, and Favorites before first frame',
    (WidgetTester tester) async {
      final fakeRepo = _FakeDbSetupRepository(
        () => const Stream.empty(),
        onCheckReady: () async => true,
      );
      await initDependencies(database: testDb, dbSetupRepository: fakeRepo);

      await tester.runAsync(preloadMainTabData);

      expect(sl<HomeCubit>().state.status, HomeStatus.loaded);
      expect(sl<HomeCubit>().state.dailyContent, isNotNull);
      expect(sl<HomeCubit>().state.categories, isNotEmpty);
      expect(sl<ContentBloc>().state.status, ContentStatus.loaded);
      expect(sl<ContentBloc>().state.contents, isNotEmpty);
      expect(sl<ContentBloc>().state.categories, isNotEmpty);
      expect(sl<FlashcardsCubit>().state.status, FlashcardsStatus.loaded);
      expect(sl<FavoritesBloc>().state.status, ContentStatus.loaded);

      final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(MyApp(router: router));
      await tester.pump();

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(MyLoadingState), findsNothing);
      expect(find.text('Daily Pick'), findsOneWidget);
      expect(find.text('Quick Quiz'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      final resetFuture = sl.reset();
      await tester.pump(const Duration(milliseconds: 50));
      await resetFuture;
    },
  );
}
