import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_daily_content_usecase.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';
import 'package:idiomer/features/quiz/domain/usecases/watch_quiz_stats_usecase.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final WatchDailyContentUseCase _watchDailyContent;
  final WatchQuizStatsUseCase _watchQuizStats;
  final WatchFlashcardGroupsUseCase _watchFlashcardGroups;
  final WatchCategoriesUseCase _watchCategories;
  final ToggleFavoriteUseCase _toggleFavorite;

  StreamSubscription<ContentDetailEntity?>? _dailyContentSub;
  StreamSubscription<QuizStatsEntity>? _quizStatsSub;
  StreamSubscription<List<FlashcardGroupEntity>>? _groupsSub;
  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  final List<Completer<void>> _pendingCompleters = [];

  HomeCubit({
    required WatchDailyContentUseCase watchDailyContent,
    required WatchQuizStatsUseCase watchQuizStats,
    required WatchFlashcardGroupsUseCase watchFlashcardGroups,
    required WatchCategoriesUseCase watchCategories,
    required ToggleFavoriteUseCase toggleFavorite,
  }) : _watchDailyContent = watchDailyContent,
       _watchQuizStats = watchQuizStats,
       _watchFlashcardGroups = watchFlashcardGroups,
       _watchCategories = watchCategories,
       _toggleFavorite = toggleFavorite,
       super(const HomeState());

  void _completeIfPending(Completer<void> completer) {
    if (!completer.isCompleted) {
      completer.complete();
    }
  }

  Future<void> watchHome() async {
    await _dailyContentSub?.cancel();
    await _quizStatsSub?.cancel();
    await _groupsSub?.cancel();
    await _categoriesSub?.cancel();
    for (final completer in _pendingCompleters) {
      _completeIfPending(completer);
    }
    _pendingCompleters.clear();
    if (isClosed) return;

    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));

    final dailyReady = Completer<void>();
    final quizReady = Completer<void>();
    final groupsReady = Completer<void>();
    final categoriesReady = Completer<void>();
    _pendingCompleters.addAll([
      dailyReady,
      quizReady,
      groupsReady,
      categoriesReady,
    ]);

    _dailyContentSub = _watchDailyContent().listen(
      (content) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: HomeStatus.loaded,
              dailyContent: content,
              errorMessage: null,
            ),
          );
        }
        _completeIfPending(dailyReady);
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: HomeStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
        _completeIfPending(dailyReady);
      },
    );

    _quizStatsSub = _watchQuizStats().listen(
      (stats) {
        if (!isClosed) {
          emit(state.copyWith(quizStats: stats));
        }
        _completeIfPending(quizReady);
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: HomeStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
        _completeIfPending(quizReady);
      },
    );

    _groupsSub = _watchFlashcardGroups().listen(
      (groups) {
        if (!isClosed) {
          emit(state.copyWith(flashcardGroups: groups));
        }
        _completeIfPending(groupsReady);
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: HomeStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
        _completeIfPending(groupsReady);
      },
    );

    _categoriesSub = _watchCategories().listen(
      (categories) {
        if (!isClosed) {
          emit(state.copyWith(categories: categories));
        }
        _completeIfPending(categoriesReady);
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: HomeStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
        _completeIfPending(categoriesReady);
      },
    );

    await Future.wait([
      dailyReady.future,
      quizReady.future,
      groupsReady.future,
      categoriesReady.future,
    ]);
  }

  Future<void> toggleDailyContentFavorite() async {
    final content = state.dailyContent;
    if (content == null) return;
    await _toggleFavorite(content.id);
  }

  @override
  Future<void> close() async {
    for (final completer in _pendingCompleters) {
      _completeIfPending(completer);
    }
    _pendingCompleters.clear();
    await _dailyContentSub?.cancel();
    await _quizStatsSub?.cancel();
    await _groupsSub?.cancel();
    await _categoriesSub?.cancel();
    return super.close();
  }
}
