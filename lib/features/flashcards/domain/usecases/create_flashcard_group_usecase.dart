import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';

class CreateFlashcardGroupUseCase {
  final FlashcardsRepository _repository;

  const CreateFlashcardGroupUseCase(this._repository);

  Future<FlashcardGroupEntity> call({
    required String name,
    int? categoryId,
    int fillIdiomCount = 0,
    int? fillCategoryId,
    IdiomType? fillType,
    IdiomRegion? fillRegion,
  }) => _repository.createGroup(
    name: name,
    categoryId: categoryId,
    fillIdiomCount: fillIdiomCount,
    fillCategoryId: fillCategoryId,
    fillType: fillType,
    fillRegion: fillRegion,
  );
}
