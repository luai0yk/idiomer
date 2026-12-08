import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';

class GenerateQuizUseCase {
  final QuizRepository _repository;

  const GenerateQuizUseCase(this._repository);

  Future<List<QuizQuestionEntity>> call({
    int questionCount = 8,
    int? flashcardGroupId,
    int? categoryId,
    IdiomType? type,
    IdiomRegion? region,
  }) => _repository.generateQuiz(
    questionCount: questionCount,
    flashcardGroupId: flashcardGroupId,
    categoryId: categoryId,
    type: type,
    region: region,
  );
}
