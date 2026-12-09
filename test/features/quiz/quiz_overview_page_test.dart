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
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:idiomer/features/quiz/domain/usecases/clear_all_quiz_attempts_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/delete_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_logs_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_review_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/watch_quiz_stats_usecase.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_overview_cubit.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_overview_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempt_history_card.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempts_bottom_sheet.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_stat_card.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_floating_button.dart';
import 'package:idiomer/shared/widgets/content/content_filter_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubContentRepository implements ContentRepository {
  final List<CategoryEntity> categories;

  _StubContentRepository(this.categories);

  @override
  Stream<List<CategoryEntity>> watchCategories() => Stream.value(categories);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubQuizRepository implements QuizRepository {
  final StreamController<QuizStatsEntity> _controller =
      StreamController<QuizStatsEntity>.broadcast();
  QuizStatsEntity _stats;
  final Map<int, QuizAttemptReviewEntity> _reviews;
  final Map<int, List<QuizAttemptLogEntity>> _logs;
  int? deletedAttemptId;
  bool clearedAll = false;

  _StubQuizRepository(
    this._stats, {
    Map<int, QuizAttemptReviewEntity> reviews = const {},
    Map<int, List<QuizAttemptLogEntity>> logs = const {},
  }) : _reviews = reviews,
       _logs = logs;

  @override
  Stream<QuizStatsEntity> watchQuizStats() async* {
    yield _stats;
    yield* _controller.stream;
  }

  @override
  Future<QuizAttemptReviewEntity?> getQuizAttemptReview(int attemptId) async =>
      _reviews[attemptId];

  @override
  Future<List<QuizAttemptLogEntity>> getQuizAttemptLogs(int attemptId) async =>
      _logs[attemptId] ?? const [];

  @override
  Future<void> deleteQuizAttempt(int attemptId) async {
    deletedAttemptId = attemptId;
    final remaining = _stats.attempts
        .where((attempt) => attempt.id != attemptId)
        .toList();
    final totalPct = remaining.fold<double>(
      0.0,
      (sum, attempt) => sum + attempt.percentage,
    );
    _stats = remaining.isEmpty
        ? const QuizStatsEntity()
        : QuizStatsEntity(
            totalQuizzes: remaining.length,
            averagePercentage: totalPct / remaining.length,
            attempts: remaining,
          );
    _controller.add(_stats);
  }

  @override
  Future<void> clearAllQuizAttempts() async {
    clearedAll = true;
    _stats = const QuizStatsEntity();
    _controller.add(_stats);
  }

  Future<void> dispose() => _controller.close();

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
    'QuizOverviewPage shows history card with percentage square, delete menu, and clear all button',
    (tester) async {
      final repo = _StubQuizRepository(
        QuizStatsEntity(
          totalQuizzes: 1,
          averagePercentage: 75,
          attempts: [
            QuizAttemptEntity(
              id: 1,
              totalQuestions: 8,
              correctAnswers: 6,
              durationSeconds: 45,
              completedAt: DateTime(2026, 11, 27, 13, 0),
            ),
          ],
        ),
      );
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider(
            create: (_) => QuizOverviewCubit(
              watchQuizStats: WatchQuizStatsUseCase(repo),
              deleteQuizAttempt: DeleteQuizAttemptUseCase(repo),
              clearAllQuizAttempts: ClearAllQuizAttemptsUseCase(repo),
              getQuizAttemptReview: GetQuizAttemptReviewUseCase(repo),
              getQuizAttemptLogs: GetQuizAttemptLogsUseCase(repo),
            )..watchStats(),
            child: const QuizOverviewPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(MyFloatingButton), findsNothing);
      expect(find.byType(QuizStatCard), findsNWidgets(2));
      expect(find.byIcon(AppIcons.clear), findsOneWidget);
      expect(find.textContaining('Repeated'), findsNothing);

      final historyCard = find.byType(QuizAttemptHistoryCard);
      expect(historyCard, findsOneWidget);
      expect(
        find.descendant(of: historyCard, matching: find.text('75%')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: historyCard, matching: find.byIcon(AppIcons.more)),
        findsOneWidget,
      );

      final newQuizCard = find.text('New Quiz');
      final statCard = find.byType(QuizStatCard).first;
      final historyHeading = find.text('Quiz History');

      expect(newQuizCard, findsOneWidget);
      expect(
        tester.getCenter(newQuizCard).dy,
        greaterThan(tester.getBottomRight(statCard).dy),
      );
      expect(
        tester.getCenter(newQuizCard).dy,
        lessThan(tester.getCenter(historyHeading).dy),
      );

      // Delete attempt via popup menu + confirmation dialog (Attempts hidden when not repeated).
      await tester.tap(find.byIcon(AppIcons.more));
      await tester.pumpAndSettle();
      expect(find.text('Attempts'), findsNothing);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Quiz?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(repo.deletedAttemptId, 1);
      expect(find.byType(QuizAttemptHistoryCard), findsNothing);
      expect(find.byIcon(AppIcons.clear), findsNothing);

      // Drain the 2s toast auto-dismiss timer before test teardown.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'QuizOverviewPage clear all button confirms and clears quiz history',
    (tester) async {
      final repo = _StubQuizRepository(
        QuizStatsEntity(
          totalQuizzes: 1,
          averagePercentage: 75,
          attempts: [
            QuizAttemptEntity(
              id: 1,
              totalQuestions: 8,
              correctAnswers: 6,
              durationSeconds: 45,
              completedAt: DateTime(2026, 11, 27, 13, 0),
            ),
          ],
        ),
      );
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider(
            create: (_) => QuizOverviewCubit(
              watchQuizStats: WatchQuizStatsUseCase(repo),
              deleteQuizAttempt: DeleteQuizAttemptUseCase(repo),
              clearAllQuizAttempts: ClearAllQuizAttemptsUseCase(repo),
              getQuizAttemptReview: GetQuizAttemptReviewUseCase(repo),
              getQuizAttemptLogs: GetQuizAttemptLogsUseCase(repo),
            )..watchStats(),
            child: const QuizOverviewPage(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byIcon(AppIcons.clear));
      await tester.pumpAndSettle();

      expect(find.text('Clear Quiz History?'), findsOneWidget);

      // Advance past the 10-second safety countdown timer.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clear All'));
      await tester.pumpAndSettle();

      expect(repo.clearedAll, isTrue);
      expect(find.byType(QuizAttemptHistoryCard), findsNothing);
      expect(find.byIcon(AppIcons.clear), findsNothing);

      // Drain the 2s toast auto-dismiss timer before test teardown.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'QuizOverviewPage shows repetition count only when repeated and launches Try Again from popup menu',
    (tester) async {
      final repeatedAttempt = QuizAttemptEntity(
        id: 1,
        totalQuestions: 8,
        correctAnswers: 7,
        durationSeconds: 40,
        completedAt: DateTime(2026, 12, 7, 13, 0),
        status: QuizAttemptStatus.submitted,
        repeatCount: 2,
      );
      final singleAttempt = QuizAttemptEntity(
        id: 2,
        totalQuestions: 8,
        correctAnswers: 5,
        durationSeconds: 50,
        completedAt: DateTime(2026, 12, 6, 12, 0),
        status: QuizAttemptStatus.timedOut,
        repeatCount: 0,
      );
      final sampleQuestion = QuizQuestionEntity(
        contentId: 10,
        englishText: 'Break the ice',
        englishMeaning: 'Start conversation',
        arabicText: 'كسر الجليد',
        correctContentId: 10,
        options: const [
          QuizOptionEntity(
            contentId: 10,
            englishText: 'Break the ice',
            englishMeaning: 'Start conversation',
            arabicText: 'كسر الجليد',
            arabicMeaning: 'بدء المحادثة',
          ),
        ],
      );
      final repo = _StubQuizRepository(
        QuizStatsEntity(
          totalQuizzes: 2,
          averagePercentage: 75,
          attempts: [repeatedAttempt, singleAttempt],
        ),
        reviews: {
          1: QuizAttemptReviewEntity(
            attempt: repeatedAttempt,
            items: [
              QuizReviewItemEntity(
                question: sampleQuestion,
                selectedContentId: 10,
              ),
            ],
          ),
        },
        logs: {
          1: [
            QuizAttemptLogEntity(
              id: 2,
              attemptId: 1,
              attemptNumber: 2,
              totalQuestions: 8,
              correctAnswers: 7,
              durationSeconds: 40,
              status: QuizAttemptStatus.submitted,
              completedAt: DateTime(2026, 12, 7, 13, 0),
            ),
            QuizAttemptLogEntity(
              id: 1,
              attemptId: 1,
              attemptNumber: 1,
              totalQuestions: 8,
              correctAnswers: 4,
              durationSeconds: 55,
              status: QuizAttemptStatus.timedOut,
              completedAt: DateTime(2026, 12, 7, 12, 0),
            ),
          ],
        },
      );
      addTearDown(repo.dispose);

      QuizSessionArgs? capturedArgs;
      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.quizOverview,
        routes: [
          GoRoute(
            path: AppRoutes.quizOverview,
            builder: (_, _) => BlocProvider(
              create: (_) => QuizOverviewCubit(
                watchQuizStats: WatchQuizStatsUseCase(repo),
                deleteQuizAttempt: DeleteQuizAttemptUseCase(repo),
                clearAllQuizAttempts: ClearAllQuizAttemptsUseCase(repo),
                getQuizAttemptReview: GetQuizAttemptReviewUseCase(repo),
                getQuizAttemptLogs: GetQuizAttemptLogsUseCase(repo),
              )..watchStats(),
              child: const QuizOverviewPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.quizSession,
            builder: (_, state) {
              capturedArgs = state.extra as QuizSessionArgs?;
              return const Scaffold(body: Text('Session Target'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Only the repeated attempt displays repetition count, without a try icon in the tile.
      expect(find.text('Repeated 2 times'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(QuizAttemptHistoryCard),
          matching: find.byIcon(AppIcons.tryAgain),
        ),
        findsNothing,
      );

      // Non-repeated attempt hides Attempts in popup menu.
      await tester.tap(find.byIcon(AppIcons.more).last);
      await tester.pumpAndSettle();
      expect(find.text('Attempts'), findsNothing);
      expect(find.text('Repeat'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      // Repeated attempt shows Attempts and opens the bottom sheet.
      await tester.tap(find.byIcon(AppIcons.more).first);
      await tester.pumpAndSettle();
      expect(find.text('Attempts'), findsOneWidget);
      expect(find.text('Repeat'), findsOneWidget);

      await tester.tap(find.text('Attempts'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizAttemptsBottomSheet), findsOneWidget);
      expect(find.text('Attempt #2'), findsOneWidget);
      expect(find.text('Attempt #1'), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      // Popup menu launches Repeat with retryAttemptId.
      await tester.tap(find.byIcon(AppIcons.more).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repeat'));
      await tester.pumpAndSettle();

      expect(find.text('Session Target'), findsOneWidget);
      expect(capturedArgs, isNotNull);
      expect(capturedArgs!.retryAttemptId, 1);
      expect(capturedArgs!.repeatQuestions, [sampleQuestion]);
    },
  );

  testWidgets(
    'QuizOverviewPage start quiz card starts random quiz on card tap and opens filter sheet on Custom Quiz',
    (tester) async {
      final repo = _StubQuizRepository(
        QuizStatsEntity(
          totalQuizzes: 1,
          averagePercentage: 80,
          attempts: [
            QuizAttemptEntity(
              id: 1,
              totalQuestions: 8,
              correctAnswers: 6,
              durationSeconds: 45,
              completedAt: DateTime(2026, 12, 7, 13, 0),
            ),
          ],
        ),
      );
      addTearDown(repo.dispose);
      final contentRepo = _StubContentRepository(const [
        CategoryEntity(
          id: 2,
          displayOrder: 1,
          englishName: 'Business',
          arabicName: 'الأعمال',
        ),
      ]);

      QuizSessionArgs? capturedArgs;
      var sessionCount = 0;
      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.quizOverview,
        routes: [
          GoRoute(
            path: AppRoutes.quizOverview,
            builder: (_, _) => BlocProvider(
              create: (_) => QuizOverviewCubit(
                watchQuizStats: WatchQuizStatsUseCase(repo),
                deleteQuizAttempt: DeleteQuizAttemptUseCase(repo),
                clearAllQuizAttempts: ClearAllQuizAttemptsUseCase(repo),
                getQuizAttemptReview: GetQuizAttemptReviewUseCase(repo),
                getQuizAttemptLogs: GetQuizAttemptLogsUseCase(repo),
                watchCategories: WatchCategoriesUseCase(contentRepo),
              )..watchStats(),
              child: const QuizOverviewPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.quizSession,
            builder: (context, state) {
              sessionCount++;
              capturedArgs = state.extra as QuizSessionArgs?;
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Session Target'),
                  ),
                ),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start Quiz'), findsOneWidget);
      expect(find.text('Custom Quiz'), findsOneWidget);

      // Tapping the card / Start Quiz launches a random quiz immediately.
      await tester.tap(find.text('New Quiz'));
      await tester.pumpAndSettle();
      expect(find.byType(ContentFilterSheet), findsNothing);
      expect(find.text('Session Target'), findsOneWidget);
      expect(sessionCount, 1);
      expect(capturedArgs, isNull);

      // Return to overview and tap Custom Quiz to open the filter sheet.
      await tester.tap(find.text('Session Target'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Custom Quiz'));
      await tester.pumpAndSettle();
      expect(find.byType(ContentFilterSheet), findsOneWidget);
      expect(find.text('Choose Quiz Sections'), findsOneWidget);
      expect(sessionCount, 1);

      await tester.tap(find.text('Slang'));
      await tester.tap(find.text('US'));
      await tester.tap(find.text('Business'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(ContentFilterSheet),
          matching: find.widgetWithText(MyButton, 'Start Quiz'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Session Target'), findsOneWidget);
      expect(sessionCount, 2);
      expect(capturedArgs, isNotNull);
      expect(capturedArgs!.type, ContentType.slang);
      expect(capturedArgs!.region, ContentRegion.us);
      expect(capturedArgs!.categoryId, 2);
      expect(capturedArgs!.title, 'Slang • US • Business');
    },
  );
}
