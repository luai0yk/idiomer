import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/flashcards/data/datasources/flashcards_local_datasource.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_assignment_result.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class FlashcardsRepositoryImpl implements FlashcardsRepository {
  final FlashcardsLocalDataSource _localDataSource;

  const FlashcardsRepositoryImpl({
    required FlashcardsLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  @override
  Stream<List<FlashcardGroupEntity>> watchGroups() =>
      _localDataSource.watchGroups();

  @override
  Stream<FlashcardGroupEntity?> watchGroup(int groupId) =>
      _localDataSource.watchGroup(groupId);

  @override
  Stream<List<ContentEntity>> watchGroupContents(int groupId) =>
      _localDataSource.watchGroupContents(groupId);

  @override
  Future<List<ContentDetailEntity>> getGroupStudyCards(int groupId) =>
      _localDataSource.getGroupStudyCards(groupId);

  @override
  Stream<List<FlashcardGroupEntity>> watchGroupsForContent(int contentId) =>
      _localDataSource.watchGroupsForContent(contentId);

  @override
  Future<FlashcardGroupEntity> createGroup({
    required String name,
    int? categoryId,
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  }) => _localDataSource.createGroup(
    name: name,
    categoryId: categoryId,
    fillContentCount: fillContentCount,
    fillCategoryId: fillCategoryId,
    fillType: fillType,
    fillRegion: fillRegion,
  );

  @override
  Future<void> renameGroup({required int groupId, required String newName}) =>
      _localDataSource.renameGroup(groupId: groupId, newName: newName);

  @override
  Future<void> deleteGroup(int groupId) =>
      _localDataSource.deleteGroup(groupId);

  @override
  Future<void> clearAllGroups() => _localDataSource.clearAllGroups();

  @override
  Future<bool> addContentToGroup({
    required int groupId,
    required int contentId,
  }) => _localDataSource.addContentToGroup(
    groupId: groupId,
    contentId: contentId,
  );

  @override
  Future<FlashcardAssignmentResult> addContentToDefaultCategoryGroup({
    required int contentId,
    required String groupName,
    int? categoryId,
  }) => _localDataSource.addContentToDefaultCategoryGroup(
    contentId: contentId,
    groupName: groupName,
    categoryId: categoryId,
  );

  @override
  Future<void> moveContentToGroup({
    required int contentId,
    required int fromGroupId,
    required int toGroupId,
  }) => _localDataSource.moveContentToGroup(
    contentId: contentId,
    fromGroupId: fromGroupId,
    toGroupId: toGroupId,
  );

  @override
  Future<void> removeContentFromGroup({
    required int groupId,
    required int contentId,
  }) => _localDataSource.removeContentFromGroup(
    groupId: groupId,
    contentId: contentId,
  );
}
