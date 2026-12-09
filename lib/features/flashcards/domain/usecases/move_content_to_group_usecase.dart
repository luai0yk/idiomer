import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class MoveContentToGroupUseCase {
  final FlashcardsRepository _repository;

  const MoveContentToGroupUseCase(this._repository);

  Future<void> call({
    required int contentId,
    required int fromGroupId,
    required int toGroupId,
  }) => _repository.moveContentToGroup(
    contentId: contentId,
    fromGroupId: fromGroupId,
    toGroupId: toGroupId,
  );
}
