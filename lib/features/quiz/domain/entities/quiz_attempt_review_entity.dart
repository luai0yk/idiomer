import 'package:equatable/equatable.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';

class QuizReviewItemEntity extends Equatable {
  final QuizQuestionEntity question;
  final int? selectedContentId;

  const QuizReviewItemEntity({
    required this.question,
    required this.selectedContentId,
  });

  bool get isCorrect => selectedContentId == question.correctContentId;
  bool get isUnanswered => selectedContentId == null;

  @override
  List<Object?> get props => [question, selectedContentId];
}

class QuizAttemptReviewEntity extends Equatable {
  final QuizAttemptEntity attempt;
  final List<QuizReviewItemEntity> items;
  final List<QuizAttemptLogEntity> attemptLogs;

  const QuizAttemptReviewEntity({
    required this.attempt,
    required this.items,
    this.attemptLogs = const [],
  });

  @override
  List<Object?> get props => [attempt, items, attemptLogs];
}
