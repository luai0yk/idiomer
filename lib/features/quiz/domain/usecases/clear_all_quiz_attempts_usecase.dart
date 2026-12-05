import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';

class ClearAllQuizAttemptsUseCase {
  final QuizRepository _repository;

  const ClearAllQuizAttemptsUseCase(this._repository);

  Future<void> call() => _repository.clearAllQuizAttempts();
}
