import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_assignment_result.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';

abstract class FlashcardsRepository {
  Stream<List<FlashcardGroupEntity>> watchGroups();

  Stream<FlashcardGroupEntity?> watchGroup(int groupId);

  Stream<List<ContentEntity>> watchGroupContents(int groupId);

  Future<List<ContentDetailEntity>> getGroupStudyCards(int groupId);

  Stream<List<FlashcardGroupEntity>> watchGroupsForContent(int contentId);

  Future<FlashcardGroupEntity> createGroup({
    required String name,
    int? categoryId,
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  });

  Future<void> renameGroup({required int groupId, required String newName});

  Future<void> deleteGroup(int groupId);

  Future<void> clearAllGroups();

  Future<bool> addContentToGroup({
    required int groupId,
    required int contentId,
  });

  Future<FlashcardAssignmentResult> addContentToDefaultCategoryGroup({
    required int contentId,
    required String groupName,
    int? categoryId,
  });

  Future<void> moveContentToGroup({
    required int contentId,
    required int fromGroupId,
    required int toGroupId,
  });

  Future<void> removeContentFromGroup({
    required int groupId,
    required int contentId,
  });
}
