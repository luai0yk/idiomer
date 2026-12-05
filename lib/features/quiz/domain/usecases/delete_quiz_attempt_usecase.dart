import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';

class DeleteQuizAttemptUseCase {
  final QuizRepository _repository;

  const DeleteQuizAttemptUseCase(this._repository);

  Future<void> call(int attemptId) => _repository.deleteQuizAttempt(attemptId);
}
