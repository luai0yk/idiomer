import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_answer_submission.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/usecases/generate_quiz_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/save_quiz_attempt_usecase.dart';

import 'quiz_session_state.dart';

class QuizSessionCubit extends Cubit<QuizSessionState> {
  final GenerateQuizUseCase _generateQuiz;
  final SaveQuizAttemptUseCase _saveQuizAttempt;
  final Random _random;
  Timer? _timer;
  int? _activeFlashcardGroupId;
  int? _activeCategoryId;
  ContentType? _activeType;
  ContentRegion? _activeRegion;
  List<QuizQuestionEntity>? _repeatQuestions;
  int? _retryAttemptId;

  QuizSessionCubit({
    required GenerateQuizUseCase generateQuiz,
    required SaveQuizAttemptUseCase saveQuizAttempt,
    Random? random,
  }) : _generateQuiz = generateQuiz,
       _saveQuizAttempt = saveQuizAttempt,
       _random = random ?? Random(),
       super(const QuizSessionState());

  Future<void> startQuiz({
    int? flashcardGroupId,
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    List<QuizQuestionEntity>? repeatQuestions,
    int? retryAttemptId,
  }) async {
    _activeFlashcardGroupId = flashcardGroupId;
    _activeCategoryId = categoryId;
    _activeType = type;
    _activeRegion = region;
    _repeatQuestions = repeatQuestions;
    _retryAttemptId = retryAttemptId;
    _timer?.cancel();
    emit(
      const QuizSessionState(
        status: QuizSessionStatus.loading,
        remainingSeconds: QuizSessionState.timeLimitSeconds,
      ),
    );

    try {
      final List<QuizQuestionEntity> questions;
      if (repeatQuestions != null) {
        questions = _shuffleQuestions(repeatQuestions);
      } else {
        questions = await _generateQuiz(
          questionCount: QuizSessionState.totalQuestionsLimit,
          flashcardGroupId: flashcardGroupId,
          categoryId: categoryId,
          type: type,
          region: region,
        );
      }
      if (isClosed) return;

      if (questions.isEmpty) {
        emit(const QuizSessionState(status: QuizSessionStatus.empty));
        return;
      }

      emit(
        QuizSessionState(
          status: QuizSessionStatus.inProgress,
          questions: questions,
          currentIndex: 0,
          selectedAnswers: const {},
          remainingSeconds: QuizSessionState.timeLimitSeconds,
        ),
      );
      _startTimer();
    } catch (e) {
      if (!isClosed) {
        emit(
          QuizSessionState(
            status: QuizSessionStatus.error,
            errorMessage: e.toString(),
          ),
        );
      }
    }
  }

  List<QuizQuestionEntity> _shuffleQuestions(List<QuizQuestionEntity> source) {
    if (source.isEmpty) return const [];

    final shuffled = source
        .map(
          (q) => QuizQuestionEntity(
            contentId: q.contentId,
            englishText: q.englishText,
            englishMeaning: q.englishMeaning,
            arabicText: q.arabicText,
            options: List<QuizOptionEntity>.from(q.options)..shuffle(_random),
            correctContentId: q.correctContentId,
          ),
        )
        .toList();

    if (shuffled.length > 1) {
      final originalIds = [for (final q in source) q.contentId];
      for (var attempt = 0; attempt < 5; attempt++) {
        shuffled.shuffle(_random);
        if (!_sameIdOrder(originalIds, shuffled)) {
          return shuffled;
        }
      }
      // Guarantee a different sequence if random shuffles matched the original order.
      if (_sameIdOrder(originalIds, shuffled)) {
        final first = shuffled.removeAt(0);
        shuffled.add(first);
      }
    }

    return shuffled;
  }

  bool _sameIdOrder(List<int> originalIds, List<QuizQuestionEntity> questions) {
    if (originalIds.length != questions.length) return false;
    for (var i = 0; i < originalIds.length; i++) {
      if (originalIds[i] != questions[i].contentId) return false;
    }
    return true;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed || state.status != QuizSessionStatus.inProgress) {
        _timer?.cancel();
        return;
      }

      final nextRemaining = state.remainingSeconds - 1;
      if (nextRemaining <= 0) {
        _timer?.cancel();
        emit(state.copyWith(remainingSeconds: 0));
        submitQuiz(timedOut: true);
      } else {
        emit(state.copyWith(remainingSeconds: nextRemaining));
      }
    });
  }

  void selectOption(int optionContentId, {int? questionIndex}) {
    if (state.status != QuizSessionStatus.inProgress || state.isSubmitting) {
      return;
    }

    final targetIndex = questionIndex ?? state.currentIndex;
    if (targetIndex < 0 || targetIndex >= state.questions.length) {
      return;
    }

    final updated = Map<int, int>.from(state.selectedAnswers)
      ..[targetIndex] = optionContentId;
    emit(state.copyWith(selectedAnswers: updated));
  }

  void nextQuestion() {
    if (!state.canGoNext) return;
    emit(state.copyWith(currentIndex: state.currentIndex + 1));
  }

  void previousQuestion() {
    if (!state.canGoPrevious) return;
    emit(state.copyWith(currentIndex: state.currentIndex - 1));
  }

  void jumpToQuestion(int index) {
    if (index < 0 || index >= state.questions.length) return;
    emit(state.copyWith(currentIndex: index));
  }

  Future<void> submitQuiz({bool timedOut = false}) async {
    if (state.status != QuizSessionStatus.inProgress || state.isSubmitting) {
      return;
    }
    if (!timedOut && !state.allAnswered) {
      return;
    }

    _timer?.cancel();
    emit(state.copyWith(isSubmitting: true));

    final elapsedSeconds = timedOut
        ? QuizSessionState.timeLimitSeconds
        : (QuizSessionState.timeLimitSeconds - state.remainingSeconds).clamp(
            0,
            QuizSessionState.timeLimitSeconds,
          );

    try {
      final submissions = <QuizAnswerSubmission>[
        for (var i = 0; i < state.questions.length; i++)
          QuizAnswerSubmission(
            contentId: state.questions[i].contentId,
            selectedContentId: state.selectedAnswers[i],
            correctContentId: state.questions[i].correctContentId,
            optionContentIds: state.questions[i].options
                .map((o) => o.contentId)
                .toList(),
          ),
      ];

      final attemptStatus = timedOut
          ? QuizAttemptStatus.timedOut
          : QuizAttemptStatus.submitted;

      final attempt = await _saveQuizAttempt(
        totalQuestions: state.totalQuestions,
        correctAnswers: state.correctAnswersCount,
        durationSeconds: elapsedSeconds,
        status: attemptStatus,
        retryAttemptId: _retryAttemptId,
        answers: submissions,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          status: QuizSessionStatus.completed,
          timedOut: timedOut,
          isSubmitting: false,
          savedAttempt: attempt,
        ),
      );
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: QuizSessionStatus.error,
            isSubmitting: false,
            errorMessage: e.toString(),
          ),
        );
      }
    }
  }

  Future<void> restartQuiz() => startQuiz(
    flashcardGroupId: _activeFlashcardGroupId,
    categoryId: _activeCategoryId,
    type: _activeType,
    region: _activeRegion,
    repeatQuestions: _repeatQuestions,
    retryAttemptId: _retryAttemptId,
  );

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
