import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/quiz/data/datasources/quiz_local_datasource.dart';
import 'package:idiomer/features/quiz/data/repositories/quiz_repository_impl.dart';
import 'package:idiomer/features/quiz/domain/usecases/generate_quiz_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_review_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/save_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_state.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_review_page.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_option_card.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quiz_test.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

  testWidgets(
    'QuizSessionPage slides between questions, navigates to QuizReviewPage on submit, and retries same questions in new order',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await seedQuizIdioms(db, total: 10);

      final dataSource = QuizLocalDataSourceImpl(
        database: db,
        random: Random(42),
      );
      final repository = QuizRepositoryImpl(localDataSource: dataSource);
      final generateQuiz = GenerateQuizUseCase(repository);
      final saveQuizAttempt = SaveQuizAttemptUseCase(repository);
      final getQuizAttemptReview = GetQuizAttemptReviewUseCase(repository);

      final cubit = QuizSessionCubit(
        generateQuiz: generateQuiz,
        saveQuizAttempt: saveQuizAttempt,
        random: Random(7),
      );
      await cubit.startQuiz();
      final initialQuestionIds = [
        for (final q in cubit.state.questions) q.contentId,
      ];

      QuizSessionCubit? retriedCubit;
      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.quizSession,
        routes: [
          GoRoute(
            path: AppRoutes.quizSession,
            builder: (context, state) {
              final args = state.extra is QuizSessionArgs
                  ? state.extra as QuizSessionArgs
                  : null;
              if (args?.repeatQuestions == null) {
                return BlocProvider.value(
                  value: cubit,
                  child: const QuizSessionPage(),
                );
              }
              retriedCubit =
                  QuizSessionCubit(
                    generateQuiz: generateQuiz,
                    saveQuizAttempt: saveQuizAttempt,
                    random: Random(99),
                  )..startQuiz(
                    repeatQuestions: args!.repeatQuestions,
                    retryAttemptId: args.retryAttemptId,
                  );
              return BlocProvider(
                create: (_) => retriedCubit!,
                child: QuizSessionPage(title: args.title),
              );
            },
          ),
          GoRoute(
            path: '${AppRoutes.quizReview}/:id',
            builder: (context, state) {
              final attemptId =
                  int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              final title = state.uri.queryParameters['title'];
              return BlocProvider(
                create: (_) =>
                    QuizReviewCubit(getQuizAttemptReview: getQuizAttemptReview),
                child: QuizReviewPage(attemptId: attemptId, title: title),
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

      // Old Previous/Next MyButtons and card counter label are removed; ghost arrow buttons exist instead.
      expect(find.widgetWithText(MyButton, 'Previous'), findsNothing);
      expect(find.widgetWithText(MyButton, 'Next'), findsNothing);
      expect(find.text('1 / 8'), findsNothing);
      expect(find.byType(PageView), findsOneWidget);
      final verticalScrollables = tester
          .widgetList<Scrollable>(find.byType(Scrollable))
          .where((s) => s.axis == Axis.vertical);
      expect(verticalScrollables, isEmpty);
      expect(find.byTooltip('Previous'), findsOneWidget);
      expect(find.byTooltip('Next'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byTooltip('Previous'),
          matching: find.byType(MyIconButton),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.byTooltip('Next'),
          matching: find.byType(MyIconButton),
        ),
        findsOneWidget,
      );

      // Ghost arrow nav sits above the options and stays compact at the start.
      final nextFinder = find.byTooltip('Next');
      final firstOptionFinder = find.byType(QuizOptionCard).first;
      expect(
        tester.getCenter(nextFinder).dy,
        lessThan(tester.getCenter(firstOptionFinder).dy),
      );
      expect(
        tester.getBottomRight(nextFinder).dx,
        lessThan(tester.getCenter(firstOptionFinder).dx),
      );

      // Navigate forward and backward using the ghost arrow buttons.
      expect(cubit.state.currentIndex, 0);
      await tester.tap(find.byTooltip('Next'));
      await tester.pumpAndSettle();
      expect(cubit.state.currentIndex, 1);

      await tester.tap(find.byTooltip('Previous'));
      await tester.pumpAndSettle();
      expect(cubit.state.currentIndex, 0);

      // Slide between questions via horizontal drag on PageView.
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(cubit.state.currentIndex, 1);

      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      expect(cubit.state.currentIndex, 0);

      // Tapping an answer option selects it and auto-advances to the next question.
      for (int i = 0; i < 8; i++) {
        expect(cubit.state.currentIndex, i);
        await tester.tap(find.byType(QuizOptionCard).first);
        await tester.pump();
        await tester.pump(AppDurations.fast + const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
      }

      expect(cubit.state.allAnswered, isTrue);
      expect(cubit.state.currentIndex, 7);

      // Submit Quiz button appears once all questions are answered.
      final submitFinder = find.widgetWithText(MyButton, 'Submit Quiz');
      expect(submitFinder, findsOneWidget);

      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      expect(cubit.state.status, QuizSessionStatus.completed);
      expect(find.byType(QuizReviewPage), findsOneWidget);
      expect(find.text('Review Answers'), findsOneWidget);
      expect(find.text('Repeat'), findsOneWidget);
      expect(find.text('Attempts'), findsNothing);
      expect(find.byIcon(AppIcons.checkCircle), findsWidgets);

      // Tapping Repeat opens a new QuizSessionPage with the same questions in a different order.
      await tester.tap(find.text('Repeat'));
      await tester.pumpAndSettle();

      expect(find.byType(QuizSessionPage), findsOneWidget);
      expect(retriedCubit, isNotNull);
      final retriedIds = [
        for (final q in retriedCubit!.state.questions) q.contentId,
      ];
      expect(retriedIds.toSet(), initialQuestionIds.toSet());
      expect(retriedIds, isNot(equals(initialQuestionIds)));

      // Complete the repeated quiz and verify it updates the existing record rather than creating a new one.
      for (int i = 0; i < 8; i++) {
        await tester.tap(find.byType(QuizOptionCard).first);
        await tester.pump();
        await tester.pump(AppDurations.fast + const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(MyButton, 'Submit Quiz'));
      await tester.pumpAndSettle();

      expect(find.byType(QuizReviewPage), findsOneWidget);
      expect(find.text('Repeated 1 time'), findsOneWidget);
      expect(find.text('Attempts'), findsOneWidget);
      final attemptId = cubit.state.savedAttempt!.id;
      final reviewAfterRetry = await tester.runAsync(
        () => dataSource.getQuizAttemptReview(attemptId),
      );
      expect(reviewAfterRetry, isNotNull);
      expect(reviewAfterRetry!.attempt.repeatCount, 1);
      expect(reviewAfterRetry.attemptLogs.length, 2);
      final allAttempts = await tester.runAsync(
        () => db.select(db.quizAttempts).get(),
      );
      expect(allAttempts!.length, 1);

      await retriedCubit!.close();
      await cubit.close();
      await db.close();
    },
  );

  testWidgets(
    'QuizSessionPage shows flat MyLoadingState with Preparing quiz text while loading',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await seedQuizIdioms(db, total: 10);

      final dataSource = QuizLocalDataSourceImpl(
        database: db,
        random: Random(42),
      );
      final repository = QuizRepositoryImpl(localDataSource: dataSource);
      final cubit = QuizSessionCubit(
        generateQuiz: GenerateQuizUseCase(repository),
        saveQuizAttempt: SaveQuizAttemptUseCase(repository),
      );

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: const QuizSessionPage(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(MyLoadingState), findsOneWidget);
      expect(find.text('Preparing quiz...'), findsOneWidget);
      expect(find.byType(MyCard), findsNothing);

      final arLocalizations = await AppLocalizations.delegate.load(
        const Locale('ar'),
      );
      expect(arLocalizations.submitQuiz, 'تأكيد الإجابات');

      await cubit.close();
      await db.close();
    },
  );

  testWidgets(
    'QuizSessionPage renders without RenderFlex overflow in compact landscape viewport',
    (tester) async {
      tester.view.physicalSize = const Size(850, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final db = AppDatabase(NativeDatabase.memory());
      await seedQuizIdioms(db, total: 10);

      final dataSource = QuizLocalDataSourceImpl(
        database: db,
        random: Random(42),
      );
      final repository = QuizRepositoryImpl(localDataSource: dataSource);
      final cubit = QuizSessionCubit(
        generateQuiz: GenerateQuizUseCase(repository),
        saveQuizAttempt: SaveQuizAttemptUseCase(repository),
        random: Random(7),
      );
      await cubit.startQuiz();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: const QuizSessionPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(QuizOptionCard), findsNWidgets(4));

      await cubit.close();
      await db.close();
    },
  );

  testWidgets(
    'QuizSessionPage leave confirmation uses standard dialog status with warning icon',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await seedQuizIdioms(db, total: 10);

      final dataSource = QuizLocalDataSourceImpl(
        database: db,
        random: Random(42),
      );
      final repository = QuizRepositoryImpl(localDataSource: dataSource);
      final cubit = QuizSessionCubit(
        generateQuiz: GenerateQuizUseCase(repository),
        saveQuizAttempt: SaveQuizAttemptUseCase(repository),
        random: Random(7),
      );
      await cubit.startQuiz();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider.value(
            value: cubit,
            child: const QuizSessionPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      final dialog = tester.widget<MyDialog>(find.byType(MyDialog));
      expect(dialog.status, DialogStatus.standard);
      expect(dialog.statusIcon, AppIcons.warning);

      await tester.tap(find.text('Stay'));
      await tester.pumpAndSettle();

      await cubit.close();
      await db.close();
    },
  );
}
