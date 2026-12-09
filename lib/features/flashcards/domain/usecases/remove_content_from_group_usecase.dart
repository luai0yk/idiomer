import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class RemoveContentFromGroupUseCase {
  final FlashcardsRepository _repository;

  const RemoveContentFromGroupUseCase(this._repository);

  Future<void> call({required int groupId, required int contentId}) =>
      _repository.removeContentFromGroup(
        groupId: groupId,
        contentId: contentId,
      );
}
