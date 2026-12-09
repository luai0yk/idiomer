import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class AddContentToGroupUseCase {
  final FlashcardsRepository _repository;

  const AddContentToGroupUseCase(this._repository);

  Future<bool> call({required int groupId, required int contentId}) =>
      _repository.addContentToGroup(groupId: groupId, contentId: contentId);
}
