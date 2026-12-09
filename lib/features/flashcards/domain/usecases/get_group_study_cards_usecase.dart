import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';

class GetGroupStudyCardsUseCase {
  final FlashcardsRepository _repository;

  const GetGroupStudyCardsUseCase(this._repository);

  Future<List<ContentDetailEntity>> call(int groupId) =>
      _repository.getGroupStudyCards(groupId);
}
