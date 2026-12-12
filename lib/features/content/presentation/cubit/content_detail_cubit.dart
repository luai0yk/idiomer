import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_content_detail_usecase.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_assignment_result.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/usecases/add_content_to_default_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/create_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/move_content_to_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/remove_content_from_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_groups_for_content_usecase.dart';

import 'content_detail_state.dart';

class ContentDetailCubit extends Cubit<ContentDetailState> {
  final WatchContentDetailUseCase _watchContentDetail;
  final ToggleFavoriteUseCase _toggleFavorite;
  final WatchGroupsForContentUseCase _watchGroupsForContent;
  final WatchFlashcardGroupsUseCase _watchAllFlashcardGroups;
  final AddContentToDefaultGroupUseCase _addContentToDefaultGroup;
  final MoveContentToGroupUseCase _moveContentToGroup;
  final CreateFlashcardGroupUseCase _createFlashcardGroup;
  final RemoveContentFromGroupUseCase _removeContentFromGroup;
  final WatchCategoriesUseCase? _watchCategories;

  StreamSubscription<ContentDetailEntity?>? _subscription;
  StreamSubscription<List<FlashcardGroupEntity>>? _contentGroupsSub;
  StreamSubscription<List<FlashcardGroupEntity>>? _allGroupsSub;
  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  int? _currentContentId;

  ContentDetailCubit({
    required WatchContentDetailUseCase watchContentDetail,
    required ToggleFavoriteUseCase toggleFavorite,
    required WatchGroupsForContentUseCase watchGroupsForContent,
    required WatchFlashcardGroupsUseCase watchAllFlashcardGroups,
    required AddContentToDefaultGroupUseCase addContentToDefaultGroup,
    required MoveContentToGroupUseCase moveContentToGroup,
    required CreateFlashcardGroupUseCase createFlashcardGroup,
    required RemoveContentFromGroupUseCase removeContentFromGroup,
    WatchCategoriesUseCase? watchCategories,
  }) : _watchContentDetail = watchContentDetail,
       _toggleFavorite = toggleFavorite,
       _watchGroupsForContent = watchGroupsForContent,
       _watchAllFlashcardGroups = watchAllFlashcardGroups,
       _addContentToDefaultGroup = addContentToDefaultGroup,
       _moveContentToGroup = moveContentToGroup,
       _createFlashcardGroup = createFlashcardGroup,
       _removeContentFromGroup = removeContentFromGroup,
       _watchCategories = watchCategories,
       super(const ContentDetailState());

  /// Seeds already-available detail data so the page renders immediately while
  /// reactive streams connect in the background.
  void seedInitialContent(ContentDetailEntity content) {
    _currentContentId = content.id;
    emit(
      ContentDetailState(status: ContentDetailStatus.loaded, content: content),
    );
  }

  Future<void> watchContent(int contentId) async {
    _currentContentId = contentId;
    await _subscription?.cancel();
    await _contentGroupsSub?.cancel();
    await _allGroupsSub?.cancel();
    await _categoriesSub?.cancel();
    if (isClosed) return;

    final hasSeededContent =
        state.status == ContentDetailStatus.loaded &&
        state.content?.id == contentId;
    if (!hasSeededContent) {
      emit(const ContentDetailState(status: ContentDetailStatus.loading));
    }

    var pickerStreamsStarted = false;
    void startPickerStreams() {
      if (pickerStreamsStarted || isClosed) return;
      pickerStreamsStarted = true;

      _allGroupsSub = _watchAllFlashcardGroups().listen((groups) {
        if (!isClosed) {
          emit(state.copyWith(allFlashcardGroups: groups));
        }
      });

      if (_watchCategories != null) {
        _categoriesSub = _watchCategories().listen((categories) {
          if (!isClosed) {
            emit(state.copyWith(categories: categories));
          }
        });
      }
    }

    _subscription = _watchContentDetail(contentId).listen(
      (detail) {
        if (isClosed) return;
        if (detail == null) {
          emit(
            state.copyWith(status: ContentDetailStatus.notFound, content: null),
          );
        } else {
          emit(
            state.copyWith(status: ContentDetailStatus.loaded, content: detail),
          );
          startPickerStreams();
        }
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: ContentDetailStatus.error,
              errorMessage: error.toString(),
            ),
          );
        }
      },
    );

    _contentGroupsSub = _watchGroupsForContent(contentId).listen((groups) {
      if (!isClosed) {
        emit(state.copyWith(flashcardGroups: groups));
      }
    });
  }

  Future<void> toggleFavorite() async {
    final contentId = _currentContentId;
    if (contentId == null) return;
    await _toggleFavorite(contentId);
  }

  Future<FlashcardAssignmentResult?> saveToDefaultFlashcardGroup({
    required String groupName,
    int? categoryId,
  }) async {
    final contentId = _currentContentId;
    if (contentId == null) return null;
    return _addContentToDefaultGroup(
      contentId: contentId,
      groupName: groupName,
      categoryId: categoryId,
    );
  }

  Future<void> moveToFlashcardGroup({
    required int fromGroupId,
    required int toGroupId,
  }) async {
    final contentId = _currentContentId;
    if (contentId == null) return;
    await _moveContentToGroup(
      contentId: contentId,
      fromGroupId: fromGroupId,
      toGroupId: toGroupId,
    );
  }

  Future<FlashcardGroupEntity?> createAndMoveToFlashcardGroup({
    required int fromGroupId,
    required String newGroupName,
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  }) async {
    final contentId = _currentContentId;
    if (contentId == null) return null;
    final created = await _createFlashcardGroup(
      name: newGroupName,
      fillContentCount: fillContentCount,
      fillCategoryId: fillCategoryId,
      fillType: fillType,
      fillRegion: fillRegion,
    );
    await _moveContentToGroup(
      contentId: contentId,
      fromGroupId: fromGroupId,
      toGroupId: created.id,
    );
    return created;
  }

  Future<void> removeFromFlashcardGroup(int groupId) async {
    final contentId = _currentContentId;
    if (contentId == null) return;
    await _removeContentFromGroup(groupId: groupId, contentId: contentId);
  }

  void retry() {
    final contentId = _currentContentId;
    if (contentId != null) {
      watchContent(contentId);
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _contentGroupsSub?.cancel();
    await _allGroupsSub?.cancel();
    await _categoriesSub?.cancel();
    return super.close();
  }
}
