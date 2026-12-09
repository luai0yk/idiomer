import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class WatchGroupContentsUseCase {
  final FlashcardsRepository _repository;

  const WatchGroupContentsUseCase(this._repository);

  Stream<List<ContentEntity>> call(int groupId) =>
      _repository.watchGroupContents(groupId);
}
