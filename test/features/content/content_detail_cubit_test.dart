import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_content_detail_usecase.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_cubit.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_state.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:idiomer/features/flashcards/domain/usecases/add_content_to_default_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/create_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/move_content_to_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/remove_content_from_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_groups_for_content_usecase.dart';

class _StubContentRepository implements ContentRepository {
  final StreamController<ContentDetailEntity?> detailController =
      StreamController<ContentDetailEntity?>.broadcast();
  final StreamController<List<CategoryEntity>> categoriesController =
      StreamController<List<CategoryEntity>>.broadcast();
  int watchCategoriesCalls = 0;

  @override
  Stream<ContentDetailEntity?> watchContentDetail(int contentId) =>
      detailController.stream;

  @override
  Stream<List<CategoryEntity>> watchCategories() {
    watchCategoriesCalls++;
    return categoriesController.stream;
  }

  Future<void> dispose() async {
    await detailController.close();
    await categoriesController.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFlashcardsRepository implements FlashcardsRepository {
  final StreamController<List<FlashcardGroupEntity>> contentGroupsController =
      StreamController<List<FlashcardGroupEntity>>.broadcast();
  final StreamController<List<FlashcardGroupEntity>> allGroupsController =
      StreamController<List<FlashcardGroupEntity>>.broadcast();
  int watchAllGroupsCalls = 0;

  @override
  Stream<List<FlashcardGroupEntity>> watchGroupsForContent(int contentId) =>
      contentGroupsController.stream;

  @override
  Stream<List<FlashcardGroupEntity>> watchGroups() {
    watchAllGroupsCalls++;
    return allGroupsController.stream;
  }

  Future<void> dispose() async {
    await contentGroupsController.close();
    await allGroupsController.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const sampleDetail = ContentDetailEntity(
    id: 1,
    englishText: 'Break the ice',
    arabicText: 'يكسر الجليد',
    definitions: [],
    examples: [],
    categories: [],
    isFavorite: false,
  );

  test(
    'seedInitialContent sets loaded state immediately and watchContent defers picker streams until detail emits',
    () async {
      final contentRepo = _StubContentRepository();
      final flashcardsRepo = _StubFlashcardsRepository();
      addTearDown(contentRepo.dispose);
      addTearDown(flashcardsRepo.dispose);

      final cubit = ContentDetailCubit(
        watchContentDetail: WatchContentDetailUseCase(contentRepo),
        toggleFavorite: ToggleFavoriteUseCase(contentRepo),
        watchGroupsForContent: WatchGroupsForContentUseCase(flashcardsRepo),
        watchAllFlashcardGroups: WatchFlashcardGroupsUseCase(flashcardsRepo),
        addContentToDefaultGroup: AddContentToDefaultGroupUseCase(
          flashcardsRepo,
        ),
        moveContentToGroup: MoveContentToGroupUseCase(flashcardsRepo),
        createFlashcardGroup: CreateFlashcardGroupUseCase(flashcardsRepo),
        removeContentFromGroup: RemoveContentFromGroupUseCase(flashcardsRepo),
        watchCategories: WatchCategoriesUseCase(contentRepo),
      );
      addTearDown(cubit.close);

      cubit.seedInitialContent(sampleDetail);
      expect(cubit.state.status, ContentDetailStatus.loaded);
      expect(cubit.state.content, sampleDetail);

      final emittedStatuses = <ContentDetailStatus>[];
      final sub = cubit.stream.listen((s) => emittedStatuses.add(s.status));
      addTearDown(sub.cancel);

      await cubit.watchContent(1);

      // Should not revert to loading or eagerly subscribe to picker streams yet.
      expect(emittedStatuses, isNot(contains(ContentDetailStatus.loading)));
      expect(flashcardsRepo.watchAllGroupsCalls, 0);
      expect(contentRepo.watchCategoriesCalls, 0);

      contentRepo.detailController.add(sampleDetail);
      await Future<void>.delayed(Duration.zero);

      expect(flashcardsRepo.watchAllGroupsCalls, 1);
      expect(contentRepo.watchCategoriesCalls, 1);
    },
  );
}
