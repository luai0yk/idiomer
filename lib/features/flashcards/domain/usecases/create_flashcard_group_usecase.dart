import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class CreateFlashcardGroupUseCase {
  final FlashcardsRepository _repository;

  const CreateFlashcardGroupUseCase(this._repository);

  Future<FlashcardGroupEntity> call({
    required String name,
    int? categoryId,
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  }) => _repository.createGroup(
    name: name,
    categoryId: categoryId,
    fillContentCount: fillContentCount,
    fillCategoryId: fillCategoryId,
    fillType: fillType,
    fillRegion: fillRegion,
  );
}
