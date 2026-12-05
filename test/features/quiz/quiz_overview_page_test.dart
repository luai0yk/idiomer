import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:idiomer/features/quiz/domain/usecases/clear_all_quiz_attempts_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/delete_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/watch_quiz_stats_usecase.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_overview_cubit.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_overview_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempt_history_card.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_stat_card.dart';
import 'package:idiomer/shared/widgets/buttons/my_floating_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubQuizRepository implements QuizRepository {
  final StreamController<QuizStatsEntity> _controller =
      StreamController<QuizStatsEntity>.broadcast();
  QuizStatsEntity _stats;
  int? deletedAttemptId;
  bool clearedAll = false;

  _StubQuizRepository(this._stats);

  @override
  Stream<QuizStatsEntity> watchQuizStats() async* {
    yield _stats;
    yield* _controller.stream;
  }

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

      // Delete attempt via popup menu + confirmation dialog.
      await tester.tap(find.byIcon(AppIcons.more));
      await tester.pumpAndSettle();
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
}
