import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/usecases/clear_all_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/create_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/delete_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/rename_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';

import 'flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  final WatchFlashcardGroupsUseCase _watchGroups;
  final CreateFlashcardGroupUseCase _createGroup;
  final RenameFlashcardGroupUseCase _renameGroup;
  final DeleteFlashcardGroupUseCase _deleteGroup;
  final ClearAllFlashcardGroupsUseCase _clearAllGroups;
  final WatchCategoriesUseCase? _watchCategories;

  StreamSubscription<List<FlashcardGroupEntity>>? _subscription;
  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  final List<Completer<void>> _pendingCompleters = [];

  FlashcardsCubit({
    required WatchFlashcardGroupsUseCase watchGroups,
    required CreateFlashcardGroupUseCase createGroup,
    required RenameFlashcardGroupUseCase renameGroup,
    required DeleteFlashcardGroupUseCase deleteGroup,
    required ClearAllFlashcardGroupsUseCase clearAllGroups,
    WatchCategoriesUseCase? watchCategories,
  }) : _watchGroups = watchGroups,
       _createGroup = createGroup,
       _renameGroup = renameGroup,
       _deleteGroup = deleteGroup,
       _clearAllGroups = clearAllGroups,
       _watchCategories = watchCategories,
       super(const FlashcardsState());

  void _completeIfPending(Completer<void> completer) {
    if (!completer.isCompleted) {
      completer.complete();
    }
  }

  Future<void> watchAll() async {
    await _subscription?.cancel();
    await _categoriesSub?.cancel();
    for (final completer in _pendingCompleters) {
      _completeIfPending(completer);
    }
    _pendingCompleters.clear();
    if (isClosed) return;

    emit(state.copyWith(status: FlashcardsStatus.loading, errorMessage: null));

    final groupsReady = Completer<void>();
    _pendingCompleters.add(groupsReady);

    _subscription = _watchGroups().listen(
      (groups) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: FlashcardsStatus.loaded,
              groups: groups,
              errorMessage: null,
            ),
          );
        }
        _completeIfPending(groupsReady);
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: FlashcardsStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
        _completeIfPending(groupsReady);
      },
    );

    Completer<void>? categoriesReady;
    if (_watchCategories != null) {
      categoriesReady = Completer<void>();
      _pendingCompleters.add(categoriesReady);
      _categoriesSub = _watchCategories().listen((categories) {
        if (!isClosed) {
          emit(state.copyWith(categories: categories));
        }
        _completeIfPending(categoriesReady!);
      }, onError: (_) => _completeIfPending(categoriesReady!));
    }

    await Future.wait([
      groupsReady.future,
      if (categoriesReady != null) categoriesReady.future,
    ]);
  }

  Future<FlashcardGroupEntity> createGroup(
    String name, {
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  }) {
    return _createGroup(
      name: name,
      fillContentCount: fillContentCount,
      fillCategoryId: fillCategoryId,
      fillType: fillType,
      fillRegion: fillRegion,
    );
  }

  Future<void> renameGroup(int groupId, String newName) {
    return _renameGroup(groupId: groupId, newName: newName);
  }

  Future<void> deleteGroup(int groupId) {
    return _deleteGroup(groupId);
  }

  Future<void> clearAllGroups() {
    return _clearAllGroups();
  }

  @override
  Future<void> close() async {
    for (final completer in _pendingCompleters) {
      _completeIfPending(completer);
    }
    _pendingCompleters.clear();
    await _subscription?.cancel();
    await _categoriesSub?.cancel();
    return super.close();
  }
}
