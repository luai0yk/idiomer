import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/quiz/data/datasources/quiz_local_datasource.dart';
import 'package:idiomer/features/quiz/data/repositories/quiz_repository_impl.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_answer_submission.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/usecases/generate_quiz_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/save_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_state.dart';

import '../content/content_local_datasource_test.dart';

Future<void> seedQuizIdioms(AppDatabase db, {int total = 10}) async {
  await seedTestDatabase(db);
  for (int i = 3; i <= total; i++) {
    await db
        .into(db.contentEntries)
        .insert(ContentEntriesCompanion.insert(id: Value(i)));
    await db
        .into(db.contentTranslations)
        .insert(
          ContentTranslationsCompanion.insert(
            contentId: i,
            languageCode: 'en',
            textValue: 'Idiom $i',
          ),
        );
    await db
        .into(db.contentTranslations)
        .insert(
          ContentTranslationsCompanion.insert(
            contentId: i,
            languageCode: 'ar',
            textValue: 'تعبير $i',
          ),
        );
    final defId = await db
        .into(db.definitions)
        .insert(DefinitionsCompanion.insert(contentId: i));
    await db
        .into(db.definitionTranslations)
        .insert(
          DefinitionTranslationsCompanion.insert(
            definitionId: defId,
            languageCode: 'en',
            meaning: 'English meaning $i',
          ),
        );
    await db
        .into(db.definitionTranslations)
        .insert(
          DefinitionTranslationsCompanion.insert(
            definitionId: defId,
            languageCode: 'ar',
            meaning: 'المعنى العربي $i',
          ),
        );
  }
}

void main() {
  late AppDatabase db;
  late QuizLocalDataSourceImpl dataSource;
  late QuizRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedQuizIdioms(db, total: 10);
    dataSource = QuizLocalDataSourceImpl(database: db, random: Random(42));
    repository = QuizRepositoryImpl(localDataSource: dataSource);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'generateQuiz builds 8 distinct questions with 4 distinct options',
    () async {
      final questions = await dataSource.generateQuiz(questionCount: 8);

      expect(questions.length, 8);
      expect(questions.map((q) => q.contentId).toSet().length, 8);
      for (final q in questions) {
        expect(q.englishMeaning, isNotEmpty);
        expect(q.options.length, 4);
        expect(q.options.any((o) => o.contentId == q.correctContentId), isTrue);
        expect(q.options.every((o) => o.englishText.isNotEmpty), isTrue);
        expect(q.options.map((o) => o.contentId).toSet().length, 4);
      }
    },
  );

  test('saveQuizAttempt updates watchQuizStats totals and averages', () async {
    final initial = await dataSource.watchQuizStats().first;
    expect(initial.hasCompletedQuiz, isFalse);
    expect(initial.totalQuizzes, 0);

    await dataSource.saveQuizAttempt(
      totalQuestions: 8,
      correctAnswers: 6,
      durationSeconds: 45,
    );
    await dataSource.saveQuizAttempt(
      totalQuestions: 8,
      correctAnswers: 8,
      durationSeconds: 30,
    );

    final stats = await dataSource.watchQuizStats().first;
    expect(stats.hasCompletedQuiz, isTrue);
    expect(stats.totalQuizzes, 2);
    expect(stats.averagePercentage, closeTo(87.5, 0.01));
    expect(stats.attempts.first.correctAnswers, 8);
  });

  test(
    'QuizSessionCubit enforces 8 questions, 120s limit, navigation, and all-answered submit',
    () async {
      final cubit = QuizSessionCubit(
        generateQuiz: GenerateQuizUseCase(repository),
        saveQuizAttempt: SaveQuizAttemptUseCase(repository),
      );
      addTearDown(cubit.close);

      await cubit.startQuiz();
      expect(cubit.state.status, QuizSessionStatus.inProgress);
      expect(cubit.state.totalQuestions, 8);
      expect(cubit.state.remainingSeconds, 120);
      expect(cubit.state.allAnswered, isFalse);

      // Submitting before all questions are answered is a no-op.
      await cubit.submitQuiz();
      expect(cubit.state.status, QuizSessionStatus.inProgress);

      for (int i = 0; i < 8; i++) {
        expect(cubit.state.currentIndex, i);
        cubit.selectOption(cubit.state.currentQuestion!.correctContentId);
        if (i < 7) {
          cubit.nextQuestion();
        }
      }

      expect(cubit.state.allAnswered, isTrue);
      cubit.previousQuestion();
      expect(cubit.state.currentIndex, 6);
      cubit.nextQuestion();
      expect(cubit.state.currentIndex, 7);

      await cubit.submitQuiz();
      expect(cubit.state.status, QuizSessionStatus.completed);
      expect(cubit.state.savedAttempt?.correctAnswers, 8);
      expect(cubit.state.savedAttempt?.totalQuestions, 8);

      final attemptId = cubit.state.savedAttempt!.id;
      final review = await dataSource.getQuizAttemptReview(attemptId);
      expect(review, isNotNull);
      expect(review!.attempt.id, attemptId);
      expect(review.items.length, 8);
      for (final item in review.items) {
        expect(item.isCorrect, isTrue);
        expect(item.question.englishMeaning, isNotEmpty);
        expect(item.question.options.length, 4);
        expect(
          item.question.options.every((o) => o.englishText.isNotEmpty),
          isTrue,
        );
      }
    },
  );

  test(
    'generateQuiz for flashcardGroupId caps at 8 and returns empty when group has fewer than 8 idioms',
    () async {
      // Seed additional idioms and test both >8 (10 idioms) and <8 (7 idioms).
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await seedQuizIdioms(db, total: 12);
      dataSource = QuizLocalDataSourceImpl(database: db, random: Random(7));

      final largeGroupId = await db
          .into(db.flashcardGroups)
          .insert(
            FlashcardGroupsCompanion.insert(
              name: 'Large Group',
              createdAt: Value(DateTime(2026)),
              updatedAt: Value(DateTime(2026)),
            ),
          );
      for (int id = 1; id <= 10; id++) {
        await db
            .into(db.flashcardGroupItems)
            .insert(
              FlashcardGroupItemsCompanion.insert(
                groupId: largeGroupId,
                contentId: id,
                createdAt: Value(DateTime(2026)),
              ),
            );
      }

      final largeQuestions = await dataSource.generateQuiz(
        questionCount: 8,
        flashcardGroupId: largeGroupId,
      );
      expect(largeQuestions.length, 8);
      for (final q in largeQuestions) {
        expect(q.contentId, inInclusiveRange(1, 10));
        expect(q.options.length, 4);
      }

      // Group with fewer than 8 idioms is not eligible for a group quiz.
      final smallGroupId = await db
          .into(db.flashcardGroups)
          .insert(
            FlashcardGroupsCompanion.insert(
              name: 'Small Group',
              createdAt: Value(DateTime(2026)),
              updatedAt: Value(DateTime(2026)),
            ),
          );
      for (int id = 1; id <= 7; id++) {
        await db
            .into(db.flashcardGroupItems)
            .insert(
              FlashcardGroupItemsCompanion.insert(
                groupId: smallGroupId,
                contentId: id,
                createdAt: Value(DateTime(2026)),
              ),
            );
      }

      final smallQuestions = await dataSource.generateQuiz(
        questionCount: 8,
        flashcardGroupId: smallGroupId,
      );
      expect(smallQuestions, isEmpty);
    },
  );

  test(
    'deleteQuizAttempt and clearAllQuizAttempts remove attempts and stats',
    () async {
      final first = await dataSource.saveQuizAttempt(
        totalQuestions: 8,
        correctAnswers: 6,
        durationSeconds: 45,
      );
      await dataSource.saveQuizAttempt(
        totalQuestions: 8,
        correctAnswers: 8,
        durationSeconds: 30,
      );

      await repository.deleteQuizAttempt(first.id);
      var stats = await dataSource.watchQuizStats().first;
      expect(stats.totalQuizzes, 1);
      expect(stats.attempts.single.correctAnswers, 8);

      await repository.clearAllQuizAttempts();
      stats = await dataSource.watchQuizStats().first;
      expect(stats.hasCompletedQuiz, isFalse);
      expect(stats.totalQuizzes, 0);
    },
  );

  test(
    'QuizSessionCubit repeats the exact same questions in a different order',
    () async {
      final originalQuestions = await dataSource.generateQuiz(questionCount: 8);
      final originalIds = [for (final q in originalQuestions) q.contentId];

      final cubit = QuizSessionCubit(
        generateQuiz: GenerateQuizUseCase(repository),
        saveQuizAttempt: SaveQuizAttemptUseCase(repository),
        random: Random(123),
      );
      addTearDown(cubit.close);

      await cubit.startQuiz(repeatQuestions: originalQuestions);

      expect(cubit.state.status, QuizSessionStatus.inProgress);
      expect(cubit.state.questions.length, originalQuestions.length);

      final repeatedIds = [for (final q in cubit.state.questions) q.contentId];
      expect(repeatedIds.toSet(), originalIds.toSet());
      expect(repeatedIds, isNot(equals(originalIds)));

      for (final repeated in cubit.state.questions) {
        final original = originalQuestions.firstWhere(
          (q) => q.contentId == repeated.contentId,
        );
        expect(repeated.correctContentId, original.correctContentId);
        expect(repeated.englishMeaning, original.englishMeaning);
        expect(
          repeated.options.map((o) => o.contentId).toSet(),
          original.options.map((o) => o.contentId).toSet(),
        );
      }
    },
  );

  test(
    'repeating a quiz with retryAttemptId updates existing attempt without creating a new record',
    () async {
      final questions = await dataSource.generateQuiz(questionCount: 8);
      final firstSubmissions = [
        for (final q in questions)
          QuizAnswerSubmission(
            contentId: q.contentId,
            selectedContentId: q.options
                .firstWhere((o) => o.contentId != q.correctContentId)
                .contentId,
            correctContentId: q.correctContentId,
            optionContentIds: [for (final o in q.options) o.contentId],
          ),
      ];

      final initialAttempt = await dataSource.saveQuizAttempt(
        totalQuestions: 8,
        correctAnswers: 0,
        durationSeconds: 120,
        status: QuizAttemptStatus.timedOut,
        answers: firstSubmissions,
      );
      expect(initialAttempt.repeatCount, 0);
      expect(initialAttempt.status, QuizAttemptStatus.timedOut);

      final reversedQuestions = questions.reversed.toList();
      final retrySubmissions = [
        for (final q in reversedQuestions)
          QuizAnswerSubmission(
            contentId: q.contentId,
            selectedContentId: q.correctContentId,
            correctContentId: q.correctContentId,
            optionContentIds: [for (final o in q.options) o.contentId],
          ),
      ];

      final updatedAttempt = await dataSource.saveQuizAttempt(
        totalQuestions: 8,
        correctAnswers: 8,
        durationSeconds: 32,
        status: QuizAttemptStatus.submitted,
        retryAttemptId: initialAttempt.id,
        answers: retrySubmissions,
      );

      expect(updatedAttempt.id, initialAttempt.id);
      expect(updatedAttempt.repeatCount, 1);
      expect(updatedAttempt.correctAnswers, 8);
      expect(updatedAttempt.durationSeconds, 32);
      expect(updatedAttempt.status, QuizAttemptStatus.submitted);
      expect(
        updatedAttempt.completedAt.isBefore(initialAttempt.completedAt),
        isFalse,
      );

      final stats = await dataSource.watchQuizStats().first;
      expect(stats.totalQuizzes, 1);
      expect(stats.attempts.single.id, initialAttempt.id);
      expect(stats.attempts.single.repeatCount, 1);

      final review = await dataSource.getQuizAttemptReview(initialAttempt.id);
      expect(review, isNotNull);
      expect(review!.items.length, 8);
      expect(
        [for (final item in review.items) item.question.contentId],
        [for (final q in reversedQuestions) q.contentId],
      );
      expect(review.items.every((item) => item.isCorrect), isTrue);
      expect(review.attemptLogs.length, 2);
      expect(review.attemptLogs.first.attemptNumber, 2);
      expect(review.attemptLogs.first.correctAnswers, 8);
      expect(review.attemptLogs.first.status, QuizAttemptStatus.submitted);
      expect(review.attemptLogs.last.attemptNumber, 1);
      expect(review.attemptLogs.last.correctAnswers, 0);
      expect(review.attemptLogs.last.status, QuizAttemptStatus.timedOut);
    },
  );

  test(
    'generateQuiz filters questions by categoryId, type, and region and falls back to full pool for distractors',
    () async {
      // Idiom 2 in seedTestDatabase has type='slang', region='us'.
      // Tag idiom 2 with category 2 ('Business') and verify filtering targets only idiom 2.
      await db
          .into(db.contentCategories)
          .insert(
            ContentCategoriesCompanion.insert(contentId: 2, categoryId: 2),
            mode: InsertMode.insertOrIgnore,
          );

      final filtered = await dataSource.generateQuiz(
        questionCount: 8,
        categoryId: 2,
        type: ContentType.slang,
        region: ContentRegion.us,
      );

      expect(filtered.length, 1);
      expect(filtered.single.contentId, 2);
      expect(filtered.single.options.length, 4);
      expect(filtered.single.options.any((o) => o.contentId == 2), isTrue);

      final emptyFiltered = await dataSource.generateQuiz(
        questionCount: 8,
        categoryId: 2,
        type: ContentType.proverb,
        region: ContentRegion.uk,
      );
      expect(emptyFiltered, isEmpty);
    },
  );
}
