import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';
import 'package:idiomer/features/quiz/domain/usecases/clear_all_quiz_attempts_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/delete_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_logs_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_review_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/watch_quiz_stats_usecase.dart';

import 'quiz_overview_state.dart';

class QuizOverviewCubit extends Cubit<QuizOverviewState> {
  final WatchQuizStatsUseCase _watchQuizStats;
  final DeleteQuizAttemptUseCase _deleteQuizAttempt;
  final ClearAllQuizAttemptsUseCase _clearAllQuizAttempts;
  final GetQuizAttemptReviewUseCase _getQuizAttemptReview;
  final GetQuizAttemptLogsUseCase _getQuizAttemptLogs;
  final WatchCategoriesUseCase? _watchCategories;
  StreamSubscription<QuizStatsEntity>? _subscription;
  StreamSubscription<List<CategoryEntity>>? _categoriesSubscription;

  QuizOverviewCubit({
    required WatchQuizStatsUseCase watchQuizStats,
    required DeleteQuizAttemptUseCase deleteQuizAttempt,
    required ClearAllQuizAttemptsUseCase clearAllQuizAttempts,
    required GetQuizAttemptReviewUseCase getQuizAttemptReview,
    required GetQuizAttemptLogsUseCase getQuizAttemptLogs,
    WatchCategoriesUseCase? watchCategories,
  }) : _watchQuizStats = watchQuizStats,
       _deleteQuizAttempt = deleteQuizAttempt,
       _clearAllQuizAttempts = clearAllQuizAttempts,
       _getQuizAttemptReview = getQuizAttemptReview,
       _getQuizAttemptLogs = getQuizAttemptLogs,
       _watchCategories = watchCategories,
       super(const QuizOverviewState());

  Future<void> watchStats() async {
    await _subscription?.cancel();
    await _categoriesSubscription?.cancel();
    if (isClosed) return;

    emit(
      state.copyWith(status: QuizOverviewStatus.loading, errorMessage: null),
    );

    _categoriesSubscription = _watchCategories?.call().listen((categories) {
      if (!isClosed) {
        emit(state.copyWith(categories: categories));
      }
    }, onError: (_, _) {});

    _subscription = _watchQuizStats().listen(
      (stats) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: QuizOverviewStatus.loaded,
              stats: stats,
              errorMessage: null,
            ),
          );
        }
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: QuizOverviewStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
      },
    );
  }

  Future<List<QuizQuestionEntity>> getAttemptQuestions(int attemptId) async {
    final review = await _getQuizAttemptReview(attemptId);
    if (review == null) return const [];
    return review.items
        .map((item) => item.question)
        .where((question) => question.options.isNotEmpty)
        .toList();
  }

  Future<List<QuizAttemptLogEntity>> getAttemptLogs(int attemptId) {
    return _getQuizAttemptLogs(attemptId);
  }

  Future<void> deleteAttempt(int attemptId) {
    return _deleteQuizAttempt(attemptId);
  }

  Future<void> clearAllAttempts() {
    return _clearAllQuizAttempts();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _categoriesSubscription?.cancel();
    return super.close();
  }
}
