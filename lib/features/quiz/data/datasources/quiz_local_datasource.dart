import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_answer_submission.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_stats_entity.dart';

abstract class QuizLocalDataSource {
  Future<List<QuizQuestionEntity>> generateQuiz({
    int questionCount = 8,
    int? flashcardGroupId,
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  });

  Stream<QuizStatsEntity> watchQuizStats();

  Future<QuizAttemptEntity> saveQuizAttempt({
    required int totalQuestions,
    required int correctAnswers,
    required int durationSeconds,
    QuizAttemptStatus status = QuizAttemptStatus.unknown,
    int? retryAttemptId,
    List<QuizAnswerSubmission> answers = const [],
  });

  Future<QuizAttemptReviewEntity?> getQuizAttemptReview(int attemptId);

  Future<List<QuizAttemptLogEntity>> getQuizAttemptLogs(int attemptId);

  Future<void> deleteQuizAttempt(int attemptId);

  Future<void> clearAllQuizAttempts();
}

class QuizLocalDataSourceImpl implements QuizLocalDataSource {
  final AppDatabase _db;
  final Random _random;

  QuizLocalDataSourceImpl({required AppDatabase database, Random? random})
    : _db = database,
      _random = random ?? Random();

  @override
  Future<List<QuizQuestionEntity>> generateQuiz({
    int questionCount = 8,
    int? flashcardGroupId,
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  }) async {
    final List<QuizOptionEntity> targetPool;
    List<QuizOptionEntity>? fullPool;
    final hasSectionFilters =
        categoryId != null || type != null || region != null;

    if (flashcardGroupId != null) {
      final groupItems = await (_db.select(
        _db.flashcardGroupItems,
      )..where((t) => t.groupId.equals(flashcardGroupId))).get();
      final groupContentIds = groupItems
          .map((e) => e.contentId)
          .toSet()
          .toList();
      if (groupContentIds.length < questionCount) return const [];

      targetPool = (await _loadOptionPool(contentIds: groupContentIds)).pool;
    } else if (hasSectionFilters) {
      targetPool = (await _loadOptionPool(
        categoryId: categoryId,
        type: type,
        region: region,
      )).pool;
    } else {
      fullPool = (await _loadOptionPool()).pool;
      targetPool = fullPool;
    }

    final validTargets = targetPool
        .where((o) => o.englishMeaning.isNotEmpty)
        .toList();
    if (flashcardGroupId != null && validTargets.length < questionCount) {
      return const [];
    }
    if (validTargets.isEmpty) return const [];

    final shuffledTargets = List<QuizOptionEntity>.from(validTargets)
      ..shuffle(_random);
    final selectedTargets = shuffledTargets
        .take(min(questionCount, shuffledTargets.length))
        .toList();

    final questions = <QuizQuestionEntity>[];
    for (final target in selectedTargets) {
      var distractorCandidates =
          targetPool
              .where(
                (candidate) =>
                    candidate.contentId != target.contentId &&
                    candidate.englishText != target.englishText &&
                    candidate.englishMeaning != target.englishMeaning,
              )
              .toList()
            ..shuffle(_random);

      if (distractorCandidates.length < 3 &&
          (flashcardGroupId != null || hasSectionFilters)) {
        fullPool ??= (await _loadOptionPool()).pool;
        distractorCandidates =
            fullPool
                .where(
                  (candidate) =>
                      candidate.contentId != target.contentId &&
                      candidate.englishText != target.englishText &&
                      candidate.englishMeaning != target.englishMeaning,
                )
                .toList()
              ..shuffle(_random);
      }

      if (distractorCandidates.isEmpty) return const [];

      final options = <QuizOptionEntity>[
        target,
        ...distractorCandidates.take(3),
      ]..shuffle(_random);

      questions.add(
        QuizQuestionEntity(
          contentId: target.contentId,
          englishText: target.englishText,
          englishMeaning: target.englishMeaning,
          arabicText: target.arabicText,
          options: options,
          correctContentId: target.contentId,
        ),
      );
    }

    return questions;
  }

  @override
  Stream<QuizStatsEntity> watchQuizStats() {
    final query = _db.select(_db.quizAttempts)
      ..orderBy([
        (t) => OrderingTerm.desc(t.completedAt),
        (t) => OrderingTerm.desc(t.id),
      ]);

    return query.watch().map((rows) {
      final attempts = rows.map(_mapAttempt).toList();
      if (attempts.isEmpty) {
        return const QuizStatsEntity();
      }
      final totalPct = attempts.fold<double>(
        0.0,
        (sum, attempt) => sum + attempt.percentage,
      );
      return QuizStatsEntity(
        totalQuizzes: attempts.length,
        averagePercentage: totalPct / attempts.length,
        attempts: attempts,
      );
    });
  }

  @override
  Future<QuizAttemptEntity> saveQuizAttempt({
    required int totalQuestions,
    required int correctAnswers,
    required int durationSeconds,
    QuizAttemptStatus status = QuizAttemptStatus.unknown,
    int? retryAttemptId,
    List<QuizAnswerSubmission> answers = const [],
  }) async {
    return _db.transaction(() async {
      final now = DateTime.now();
      late final int id;

      final existing = retryAttemptId == null
          ? null
          : await (_db.select(
              _db.quizAttempts,
            )..where((t) => t.id.equals(retryAttemptId))).getSingleOrNull();

      if (existing != null) {
        id = existing.id;
        final existingLogs = await (_db.select(
          _db.quizAttemptLogs,
        )..where((t) => t.attemptId.equals(id))).get();

        // Seed log #1 from the pre-migration attempt if no log entries existed yet.
        var nextAttemptNumber = existingLogs.length + 1;
        if (existingLogs.isEmpty) {
          await _db
              .into(_db.quizAttemptLogs)
              .insert(
                QuizAttemptLogsCompanion.insert(
                  attemptId: id,
                  attemptNumber: 1,
                  totalQuestions: existing.totalQuestions,
                  correctAnswers: existing.correctAnswers,
                  durationSeconds: existing.durationSeconds,
                  status: Value(existing.status),
                  completedAt: Value(existing.completedAt),
                ),
              );
          nextAttemptNumber = 2;
        }

        await (_db.update(
          _db.quizAttempts,
        )..where((t) => t.id.equals(id))).write(
          QuizAttemptsCompanion(
            totalQuestions: Value(totalQuestions),
            correctAnswers: Value(correctAnswers),
            durationSeconds: Value(durationSeconds),
            completedAt: Value(now),
            status: Value(status.storageValue),
            repeatCount: Value(existing.repeatCount + 1),
          ),
        );
        await (_db.delete(
          _db.quizAttemptAnswers,
        )..where((t) => t.attemptId.equals(id))).go();

        await _db
            .into(_db.quizAttemptLogs)
            .insert(
              QuizAttemptLogsCompanion.insert(
                attemptId: id,
                attemptNumber: nextAttemptNumber,
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                status: Value(status.storageValue),
                completedAt: Value(now),
              ),
            );
      } else {
        id = await _db
            .into(_db.quizAttempts)
            .insert(
              QuizAttemptsCompanion.insert(
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                completedAt: Value(now),
                status: Value(status.storageValue),
              ),
            );
        await _db
            .into(_db.quizAttemptLogs)
            .insert(
              QuizAttemptLogsCompanion.insert(
                attemptId: id,
                attemptNumber: 1,
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                status: Value(status.storageValue),
                completedAt: Value(now),
              ),
            );
      }

      for (var i = 0; i < answers.length; i++) {
        final answer = answers[i];
        await _db
            .into(_db.quizAttemptAnswers)
            .insert(
              QuizAttemptAnswersCompanion.insert(
                attemptId: id,
                questionOrder: i,
                contentId: answer.contentId,
                selectedContentId: Value(answer.selectedContentId),
                correctContentId: answer.correctContentId,
                optionContentIds: jsonEncode(answer.optionContentIds),
              ),
            );
      }

      final row = await (_db.select(
        _db.quizAttempts,
      )..where((t) => t.id.equals(id))).getSingle();
      return _mapAttempt(row);
    });
  }

  @override
  Future<QuizAttemptReviewEntity?> getQuizAttemptReview(int attemptId) async {
    final attemptRow = await (_db.select(
      _db.quizAttempts,
    )..where((t) => t.id.equals(attemptId))).getSingleOrNull();
    if (attemptRow == null) return null;

    final answerRows =
        await (_db.select(_db.quizAttemptAnswers)
              ..where((t) => t.attemptId.equals(attemptId))
              ..orderBy([(t) => OrderingTerm.asc(t.questionOrder)]))
            .get();

    final attempt = _mapAttempt(attemptRow);
    final attemptLogs = await getQuizAttemptLogs(attemptId);

    if (answerRows.isEmpty) {
      return QuizAttemptReviewEntity(
        attempt: attempt,
        items: const [],
        attemptLogs: attemptLogs,
      );
    }

    final neededIds = <int>{};
    final parsedOptionIdsByRow = <int, List<int>>{};

    for (final row in answerRows) {
      neededIds.add(row.contentId);
      neededIds.add(row.correctContentId);
      if (row.selectedContentId != null) {
        neededIds.add(row.selectedContentId!);
      }
      final decoded = (jsonDecode(row.optionContentIds) as List<dynamic>)
          .map((e) => e as int)
          .toList();
      parsedOptionIdsByRow[row.id] = decoded;
      neededIds.addAll(decoded);
    }

    final loaded = await _loadOptionPool(contentIds: neededIds.toList());
    final optionById = <int, QuizOptionEntity>{
      for (final opt in loaded.pool) opt.contentId: opt,
    };

    final items = <QuizReviewItemEntity>[];
    for (final row in answerRows) {
      final optionIds = parsedOptionIdsByRow[row.id] ?? const [];
      final options = <QuizOptionEntity>[
        for (final optId in optionIds)
          if (optionById.containsKey(optId)) optionById[optId]!,
      ];

      final question = QuizQuestionEntity(
        contentId: row.contentId,
        englishText: loaded.contentTexts[row.contentId] ?? '',
        englishMeaning: optionById[row.contentId]?.englishMeaning ?? '',
        arabicText: optionById[row.contentId]?.arabicText ?? '',
        options: options,
        correctContentId: row.correctContentId,
      );

      items.add(
        QuizReviewItemEntity(
          question: question,
          selectedContentId: row.selectedContentId,
        ),
      );
    }

    return QuizAttemptReviewEntity(
      attempt: attempt,
      items: items,
      attemptLogs: attemptLogs,
    );
  }

  @override
  Future<List<QuizAttemptLogEntity>> getQuizAttemptLogs(int attemptId) async {
    final logRows =
        await (_db.select(_db.quizAttemptLogs)
              ..where((t) => t.attemptId.equals(attemptId))
              ..orderBy([(t) => OrderingTerm.desc(t.attemptNumber)]))
            .get();

    if (logRows.isNotEmpty) {
      return logRows.map(_mapAttemptLog).toList();
    }

    final attemptRow = await (_db.select(
      _db.quizAttempts,
    )..where((t) => t.id.equals(attemptId))).getSingleOrNull();
    if (attemptRow == null) return const [];
    return [QuizAttemptLogEntity.fromAttempt(_mapAttempt(attemptRow))];
  }

  @override
  Future<void> deleteQuizAttempt(int attemptId) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.quizAttemptLogs,
      )..where((t) => t.attemptId.equals(attemptId))).go();
      await (_db.delete(
        _db.quizAttemptAnswers,
      )..where((t) => t.attemptId.equals(attemptId))).go();
      await (_db.delete(
        _db.quizAttempts,
      )..where((t) => t.id.equals(attemptId))).go();
    });
  }

  @override
  Future<void> clearAllQuizAttempts() async {
    await _db.transaction(() async {
      await _db.delete(_db.quizAttemptLogs).go();
      await _db.delete(_db.quizAttemptAnswers).go();
      await _db.delete(_db.quizAttempts).go();
    });
  }

  Future<({List<QuizOptionEntity> pool, Map<int, String> contentTexts})>
  _loadOptionPool({
    List<int>? contentIds,
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  }) async {
    final ctEn = _db.alias(_db.contentTranslations, 'it_en');
    final ctAr = _db.alias(_db.contentTranslations, 'it_ar');
    final defFirst = _db.alias(_db.definitions, 'def_first');
    final dtEn = _db.alias(_db.definitionTranslations, 'dt_en');
    final dtAr = _db.alias(_db.definitionTranslations, 'dt_ar');

    final query = _db.select(_db.contentEntries).join([
      if (categoryId != null)
        innerJoin(
          _db.contentCategories,
          _db.contentCategories.contentId.equalsExp(_db.contentEntries.id) &
              _db.contentCategories.categoryId.equals(categoryId),
          useColumns: false,
        ),
      innerJoin(
        ctEn,
        ctEn.contentId.equalsExp(_db.contentEntries.id) &
            ctEn.languageCode.equals('en'),
      ),
      leftOuterJoin(
        ctAr,
        ctAr.contentId.equalsExp(_db.contentEntries.id) &
            ctAr.languageCode.equals('ar'),
      ),
      leftOuterJoin(
        defFirst,
        defFirst.contentId.equalsExp(_db.contentEntries.id) &
            defFirst.displayOrder.equals(1),
      ),
      leftOuterJoin(
        dtEn,
        dtEn.definitionId.equalsExp(defFirst.id) &
            dtEn.languageCode.equals('en'),
      ),
      leftOuterJoin(
        dtAr,
        dtAr.definitionId.equalsExp(defFirst.id) &
            dtAr.languageCode.equals('ar'),
      ),
    ]);

    if (contentIds != null) {
      if (contentIds.isEmpty) {
        return (
          pool: const <QuizOptionEntity>[],
          contentTexts: <int, String>{},
        );
      }
      query.where(_db.contentEntries.id.isIn(contentIds));
    }
    if (type != null) {
      query.where(_db.contentEntries.type.equals(type.dbValue));
    }
    if (region != null) {
      query.where(_db.contentEntries.region.isIn(region.filterDbValues));
    }

    final rows = await query.get();
    final pool = <QuizOptionEntity>[];
    final contentTexts = <int, String>{};

    for (final row in rows) {
      final entry = row.readTable(_db.contentEntries);
      final en = row.readTable(ctEn);
      final ar = row.readTableOrNull(ctAr);
      final enDef = row.readTableOrNull(dtEn);
      final arDef = row.readTableOrNull(dtAr);

      final englishText = en.textValue.trim();
      final arabicText = ar?.textValue.trim() ?? '';
      if (englishText.isEmpty) continue;

      contentTexts[entry.id] = englishText;
      pool.add(
        QuizOptionEntity(
          contentId: entry.id,
          englishText: englishText,
          englishMeaning: enDef?.meaning.trim() ?? '',
          arabicText: arabicText,
          arabicMeaning: arDef?.meaning.trim() ?? '',
        ),
      );
    }

    return (pool: pool, contentTexts: contentTexts);
  }

  QuizAttemptEntity _mapAttempt(QuizAttempt row) {
    return QuizAttemptEntity(
      id: row.id,
      totalQuestions: row.totalQuestions,
      correctAnswers: row.correctAnswers,
      durationSeconds: row.durationSeconds,
      completedAt: row.completedAt,
      status: QuizAttemptStatus.fromStorage(row.status),
      repeatCount: row.repeatCount,
    );
  }

  QuizAttemptLogEntity _mapAttemptLog(QuizAttemptLog row) {
    return QuizAttemptLogEntity(
      id: row.id,
      attemptId: row.attemptId,
      attemptNumber: row.attemptNumber,
      totalQuestions: row.totalQuestions,
      correctAnswers: row.correctAnswers,
      durationSeconds: row.durationSeconds,
      status: QuizAttemptStatus.fromStorage(row.status),
      completedAt: row.completedAt,
    );
  }
}
