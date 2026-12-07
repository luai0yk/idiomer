import 'package:equatable/equatable.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';

class QuizAttemptLogEntity extends Equatable {
  final int id;
  final int attemptId;
  final int attemptNumber;
  final int totalQuestions;
  final int correctAnswers;
  final int durationSeconds;
  final QuizAttemptStatus status;
  final DateTime completedAt;

  const QuizAttemptLogEntity({
    required this.id,
    required this.attemptId,
    required this.attemptNumber,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.durationSeconds,
    this.status = QuizAttemptStatus.unknown,
    required this.completedAt,
  });

  factory QuizAttemptLogEntity.fromAttempt(QuizAttemptEntity attempt) {
    return QuizAttemptLogEntity(
      id: attempt.id,
      attemptId: attempt.id,
      attemptNumber: 1,
      totalQuestions: attempt.totalQuestions,
      correctAnswers: attempt.correctAnswers,
      durationSeconds: attempt.durationSeconds,
      status: attempt.status,
      completedAt: attempt.completedAt,
    );
  }

  double get percentage =>
      totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100.0 : 0.0;

  @override
  List<Object?> get props => [
    id,
    attemptId,
    attemptNumber,
    totalQuestions,
    correctAnswers,
    durationSeconds,
    status,
    completedAt,
  ];
}
