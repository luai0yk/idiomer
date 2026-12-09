import 'package:idiomer/features/flashcards/domain/entities/flashcard_assignment_result.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class AddContentToDefaultGroupUseCase {
  final FlashcardsRepository _repository;

  const AddContentToDefaultGroupUseCase(this._repository);

  Future<FlashcardAssignmentResult> call({
    required int contentId,
    required String groupName,
    int? categoryId,
  }) => _repository.addContentToDefaultCategoryGroup(
    contentId: contentId,
    groupName: groupName,
    categoryId: categoryId,
  );
}
