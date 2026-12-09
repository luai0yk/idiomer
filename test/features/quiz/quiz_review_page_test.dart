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
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_review_usecase.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_cubit.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_review_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempts_bottom_sheet.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubQuizReviewRepository implements QuizRepository {
  final QuizAttemptReviewEntity review;

  _StubQuizReviewRepository(this.review);

  @override
  Future<QuizAttemptReviewEntity?> getQuizAttemptReview(int attemptId) async =>
      review;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

QuizQuestionEntity _buildQuestion(int id) {
  return QuizQuestionEntity(
    contentId: id,
    englishText: 'Idiom $id',
    englishMeaning: 'Meaning $id',
    arabicText: 'تعبير $id',
    correctContentId: id,
    options: [
      QuizOptionEntity(
        contentId: id,
        englishText: 'Idiom $id',
        englishMeaning: 'Meaning $id',
        arabicText: 'تعبير $id',
        arabicMeaning: 'معنى $id',
      ),
      QuizOptionEntity(
        contentId: id + 100,
        englishText: 'Distractor ${id}a',
        englishMeaning: 'Other ${id}a',
        arabicText: 'خيار $idأ',
        arabicMeaning: 'معنى آخر $idأ',
      ),
    ],
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

  testWidgets(
    'QuizReviewPage renders home-style top summary card with progress bar, status icon, repetition count, and Try Again',
    (tester) async {
      final q1 = _buildQuestion(1);
      final q2 = _buildQuestion(2);
      final q3 = _buildQuestion(3);
      final review = QuizAttemptReviewEntity(
        attempt: QuizAttemptEntity(
          id: 7,
          totalQuestions: 3,
          correctAnswers: 2,
          durationSeconds: 45,
          completedAt: DateTime(2026, 12, 7, 10, 30),
          status: QuizAttemptStatus.submitted,
          repeatCount: 2,
        ),
        items: [
          QuizReviewItemEntity(question: q1, selectedContentId: 1),
          QuizReviewItemEntity(question: q2, selectedContentId: 102),
          QuizReviewItemEntity(question: q3, selectedContentId: null),
        ],
        attemptLogs: [
          QuizAttemptLogEntity(
            id: 2,
            attemptId: 7,
            attemptNumber: 2,
            totalQuestions: 3,
            correctAnswers: 2,
            durationSeconds: 45,
            status: QuizAttemptStatus.submitted,
            completedAt: DateTime(2026, 12, 7, 10, 30),
          ),
          QuizAttemptLogEntity(
            id: 1,
            attemptId: 7,
            attemptNumber: 1,
            totalQuestions: 3,
            correctAnswers: 1,
            durationSeconds: 60,
            status: QuizAttemptStatus.timedOut,
            completedAt: DateTime(2026, 12, 7, 9, 30),
          ),
        ],
      );

      final repo = _StubQuizReviewRepository(review);
      QuizSessionArgs? capturedArgs;

      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: '${AppRoutes.quizReview}/7',
        routes: [
          GoRoute(
            path: '${AppRoutes.quizReview}/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              return BlocProvider(
                create: (_) => QuizReviewCubit(
                  getQuizAttemptReview: GetQuizAttemptReviewUseCase(repo),
                ),
                child: QuizReviewPage(attemptId: id, title: 'Travel Idioms'),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.quizSession,
            builder: (context, state) {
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

      expect(find.text('Review Answers'), findsOneWidget);
      expect(find.text('Your Score'), findsOneWidget);
      expect(find.text('2 / 3'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
      expect(find.byType(MyProgressBar), findsNothing);
      expect(find.text('00:45'), findsOneWidget);
      expect(find.text('Repeated 2 times'), findsOneWidget);
      expect(find.byIcon(AppIcons.doneAll), findsOneWidget);
      expect(find.byIcon(AppIcons.repeat), findsWidgets);
      expect(find.text('Repeat'), findsOneWidget);
      expect(find.text('Attempts'), findsOneWidget);

      await tester.tap(find.text('Attempts'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizAttemptsBottomSheet), findsOneWidget);
      expect(find.text('Attempt #2'), findsOneWidget);
      expect(find.text('Attempt #1'), findsOneWidget);
      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Unanswered'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Unanswered'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Repeat'));
      await tester.pumpAndSettle();

      expect(find.text('Session Target'), findsOneWidget);
      expect(capturedArgs, isNotNull);
      expect(capturedArgs!.title, 'Travel Idioms');
      expect(capturedArgs!.retryAttemptId, 7);
      expect(capturedArgs!.repeatQuestions, [q1, q2, q3]);
    },
  );

  testWidgets(
    'QuizReviewPage displays time watermark for timedOut and help watermark for unknown status',
    (tester) async {
      final q1 = _buildQuestion(1);
      final timedOutRepo = _StubQuizReviewRepository(
        QuizAttemptReviewEntity(
          attempt: QuizAttemptEntity(
            id: 8,
            totalQuestions: 1,
            correctAnswers: 0,
            durationSeconds: 120,
            completedAt: DateTime(2026, 12, 7, 10, 30),
            status: QuizAttemptStatus.timedOut,
          ),
          items: [QuizReviewItemEntity(question: q1, selectedContentId: null)],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider(
            create: (_) => QuizReviewCubit(
              getQuizAttemptReview: GetQuizAttemptReviewUseCase(timedOutRepo),
            ),
            child: const QuizReviewPage(attemptId: 8),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.time), findsWidgets);
      expect(find.byIcon(AppIcons.doneAll), findsNothing);
      expect(find.byIcon(AppIcons.help), findsNothing);
      expect(find.text('Attempts'), findsNothing);

      final defaultRepo = _StubQuizReviewRepository(
        QuizAttemptReviewEntity(
          attempt: QuizAttemptEntity(
            id: 9,
            totalQuestions: 1,
            correctAnswers: 1,
            durationSeconds: 15,
            completedAt: DateTime(2026, 12, 7, 10, 30),
            status: QuizAttemptStatus.unknown,
          ),
          items: [QuizReviewItemEntity(question: q1, selectedContentId: 1)],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider(
            key: const ValueKey('default_provider'),
            create: (_) => QuizReviewCubit(
              getQuizAttemptReview: GetQuizAttemptReviewUseCase(defaultRepo),
            ),
            child: const QuizReviewPage(key: ValueKey(9), attemptId: 9),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.help), findsOneWidget);
      expect(find.byIcon(AppIcons.doneAll), findsNothing);
    },
  );
}
