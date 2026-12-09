import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/quiz/data/datasources/quiz_local_datasource.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_answer_submission.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';

class QuizRepositoryImpl implements QuizRepository {
  final QuizLocalDataSource _localDataSource;

  const QuizRepositoryImpl({required QuizLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  @override
  Future<List<QuizQuestionEntity>> generateQuiz({
    int questionCount = 8,
    int? flashcardGroupId,
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  }) => _localDataSource.generateQuiz(
    questionCount: questionCount,
    flashcardGroupId: flashcardGroupId,
    categoryId: categoryId,
    type: type,
    region: region,
  );

  @override
  Stream<QuizStatsEntity> watchQuizStats() => _localDataSource.watchQuizStats();

  @override
  Future<QuizAttemptEntity> saveQuizAttempt({
    required int totalQuestions,
    required int correctAnswers,
    required int durationSeconds,
    QuizAttemptStatus status = QuizAttemptStatus.unknown,
    int? retryAttemptId,
    List<QuizAnswerSubmission> answers = const [],
  }) => _localDataSource.saveQuizAttempt(
    totalQuestions: totalQuestions,
    correctAnswers: correctAnswers,
    durationSeconds: durationSeconds,
    status: status,
    retryAttemptId: retryAttemptId,
    answers: answers,
  );

  @override
  Future<QuizAttemptReviewEntity?> getQuizAttemptReview(int attemptId) =>
      _localDataSource.getQuizAttemptReview(attemptId);

  @override
  Future<List<QuizAttemptLogEntity>> getQuizAttemptLogs(int attemptId) =>
      _localDataSource.getQuizAttemptLogs(attemptId);

  @override
  Future<void> deleteQuizAttempt(int attemptId) =>
      _localDataSource.deleteQuizAttempt(attemptId);

  @override
  Future<void> clearAllQuizAttempts() =>
      _localDataSource.clearAllQuizAttempts();
}
