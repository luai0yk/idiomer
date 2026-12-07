import 'package:equatable/equatable.dart';

enum QuizAttemptStatus {
  unknown,
  submitted,
  timedOut;

  static QuizAttemptStatus fromStorage(String? value) {
    return switch (value) {
      'submitted' => QuizAttemptStatus.submitted,
      'timedOut' => QuizAttemptStatus.timedOut,
      _ => QuizAttemptStatus.unknown,
    };
  }

  String get storageValue => name;
}

class QuizAttemptEntity extends Equatable {
  final int id;
  final int totalQuestions;
  final int correctAnswers;
  final int durationSeconds;
  final DateTime completedAt;
  final QuizAttemptStatus status;
  final int repeatCount;

  const QuizAttemptEntity({
    required this.id,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.durationSeconds,
    required this.completedAt,
    this.status = QuizAttemptStatus.unknown,
    this.repeatCount = 0,
  });

  double get percentage =>
      totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100.0 : 0.0;

  @override
  List<Object?> get props => [
    id,
    totalQuestions,
    correctAnswers,
    durationSeconds,
    completedAt,
    status,
    repeatCount,
  ];
}
