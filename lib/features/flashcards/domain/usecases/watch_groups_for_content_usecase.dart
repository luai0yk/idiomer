import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class WatchGroupsForContentUseCase {
  final FlashcardsRepository _repository;

  const WatchGroupsForContentUseCase(this._repository);

  Stream<List<FlashcardGroupEntity>> call(int contentId) =>
      _repository.watchGroupsForContent(contentId);
}
