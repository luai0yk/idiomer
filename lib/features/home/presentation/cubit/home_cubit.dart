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

  Future<void> watchHome() async {
    await _dailyContentSub?.cancel();
    await _quizStatsSub?.cancel();
    await _groupsSub?.cancel();
    await _categoriesSub?.cancel();
    if (isClosed) return;

    emit(state.copyWith(status: HomeStatus.loading, errorMessage: null));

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
      },
    );

    _quizStatsSub = _watchQuizStats().listen(
      (stats) {
        if (!isClosed) {
          emit(state.copyWith(quizStats: stats));
        }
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
      },
    );

    _groupsSub = _watchFlashcardGroups().listen(
      (groups) {
        if (!isClosed) {
          emit(state.copyWith(flashcardGroups: groups));
        }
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
      },
    );

    _categoriesSub = _watchCategories().listen(
      (categories) {
        if (!isClosed) {
          emit(state.copyWith(categories: categories));
        }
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
      },
    );
  }

  Future<void> toggleDailyContentFavorite() async {
    final content = state.dailyContent;
    if (content == null) return;
    await _toggleFavorite(content.id);
  }

  @override
  Future<void> close() async {
    await _dailyContentSub?.cancel();
    await _quizStatsSub?.cancel();
    await _groupsSub?.cancel();
    await _categoriesSub?.cancel();
    return super.close();
  }
}
