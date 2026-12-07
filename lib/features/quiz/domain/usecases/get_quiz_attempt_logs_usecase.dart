import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';

class GetQuizAttemptLogsUseCase {
  final QuizRepository _repository;

  const GetQuizAttemptLogsUseCase(this._repository);

  Future<List<QuizAttemptLogEntity>> call(int attemptId) =>
      _repository.getQuizAttemptLogs(attemptId);
}
