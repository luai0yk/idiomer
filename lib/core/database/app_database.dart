import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:idiomer/core/database/database_paths.dart';
import 'package:idiomer/core/database/tables/content_tables.dart';
import 'package:idiomer/core/database/tables/flashcard_tables.dart';
import 'package:idiomer/core/database/tables/quiz_tables.dart';

part 'app_database.g.dart';

/// Main Drift database managing the pre-populated English–Arabic language
/// content schema alongside user-local tables such as [FavoriteContents],
/// [FlashcardGroups], [FlashcardGroupItems], and [QuizAttempts].
@DriftDatabase(
  tables: [
    Languages,
    Categories,
    CategoryTranslations,
    ContentEntries,
    ContentTranslations,
    ContentVariants,
    Definitions,
    DefinitionTranslations,
    Examples,
    ExampleTranslations,
    ContentCategories,
    FavoriteContents,
    FlashcardGroups,
    FlashcardGroupItems,
    QuizAttempts,
    QuizAttemptAnswers,
    QuizAttemptLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor, DatabasePaths? paths])
    : super(executor ?? _openConnection(paths ?? const DatabasePaths()));

  static QueryExecutor _openConnection(DatabasePaths paths) {
    return LazyDatabase(() async {
      final dbFile = await paths.getDatabaseFile();
      if (!await dbFile.exists() || await dbFile.length() == 0) {
        throw StateError(
          'Database file is not ready at ${dbFile.path}. '
          'Complete database setup before opening AppDatabase.',
        );
      }
      return NativeDatabase.createInBackground(dbFile);
    });
  }

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      // Pre-populated databases already have core tables with user_version = 0,
      // whereas fresh test databases need all tables created.
      final existingCoreTable = await customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'contents'",
      ).get();

      if (existingCoreTable.isEmpty) {
        await m.createAll();
        return;
      }

      await _ensureLocalTablesCreated(m);
      await _ensureCoreSchemaUpgrades(m);
      await _ensureQuizAttemptTrackingColumns(m);
      await _ensureQuizAttemptLogsTable(m);
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 3) {
        await _ensureLocalTablesCreated(m);
      }
      if (from < 4) {
        await _ensureCoreSchemaUpgrades(m);
      }
      if (from < 5) {
        await _ensureQuizAttemptTrackingColumns(m);
      }
      if (from < 6) {
        await _ensureQuizAttemptLogsTable(m);
      }
      if (from < 7) {
        await _ensureCoreSchemaUpgrades(m);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _ensureLocalTablesCreated(Migrator m) async {
    final existingTables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
      "('favorite_contents', 'flashcard_groups', 'flashcard_group_items', 'quiz_attempts', 'quiz_attempt_answers')",
    ).get();
    final tableNames = existingTables
        .map((row) => row.read<String>('name'))
        .toSet();

    if (!tableNames.contains('favorite_contents')) {
      await m.createTable(favoriteContents);
    }
    if (!tableNames.contains('flashcard_groups')) {
      await m.createTable(flashcardGroups);
    }
    if (!tableNames.contains('flashcard_group_items')) {
      await m.createTable(flashcardGroupItems);
      await m.createIndex(flashcardGroupItemsGroupIdx);
      await m.createIndex(flashcardGroupItemsContentIdx);
    }
    if (!tableNames.contains('quiz_attempts')) {
      await m.createTable(quizAttempts);
      await m.createIndex(quizAttemptsCompletedAtIdx);
    }
    if (!tableNames.contains('quiz_attempt_answers')) {
      await m.createTable(quizAttemptAnswers);
      await m.createIndex(quizAttemptAnswersAttemptIdx);
    }
    await _ensureQuizAttemptLogsTable(m);
  }

  Future<void> _ensureCoreSchemaUpgrades(Migrator m) async {
    final contentColumns = await customSelect(
      "PRAGMA table_info('contents')",
    ).get();
    final contentColumnNames = contentColumns
        .map((row) => row.read<String>('name'))
        .toSet();
    if (!contentColumnNames.contains('popularity_score')) {
      await m.addColumn(contentEntries, contentEntries.popularityScore);
    }
    if (!contentColumnNames.contains('type')) {
      await m.addColumn(contentEntries, contentEntries.type);
    }
    if (!contentColumnNames.contains('region')) {
      await m.addColumn(contentEntries, contentEntries.region);
    }

    final variantTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'content_variants'",
    ).get();
    if (variantTable.isEmpty) {
      await m.createTable(contentVariants);
    }
  }

  Future<void> _ensureQuizAttemptTrackingColumns(Migrator m) async {
    final columns = await customSelect(
      "PRAGMA table_info('quiz_attempts')",
    ).get();
    final columnNames = columns.map((row) => row.read<String>('name')).toSet();
    if (!columnNames.contains('status')) {
      await m.addColumn(quizAttempts, quizAttempts.status);
    }
    if (!columnNames.contains('repeat_count')) {
      await m.addColumn(quizAttempts, quizAttempts.repeatCount);
    }
  }

  Future<void> _ensureQuizAttemptLogsTable(Migrator m) async {
    final table = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'quiz_attempt_logs'",
    ).get();
    if (table.isEmpty) {
      await m.createTable(quizAttemptLogs);
      await m.createIndex(quizAttemptLogsAttemptIdx);
    }
  }

  /// Verifies that the database is readable, contains the core schema
  /// (including `type`, `region`, integer category IDs, and updated `content_variants`),
  /// and has at least one content record.
  Future<bool> verifyReady() async {
    try {
      final tables = await customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
        "('contents', 'content_translations', 'content_variants', 'categories', 'category_translations', "
        "'definitions', 'definition_translations', 'examples', 'example_translations', "
        "'content_categories', 'favorite_contents', 'flashcard_groups', "
        "'flashcard_group_items', 'quiz_attempts', 'quiz_attempt_answers', 'quiz_attempt_logs')",
      ).get();

      if (tables.length < 16) return false;

      final contentCols = await customSelect(
        "PRAGMA table_info('contents')",
      ).get();
      final contentColNames = contentCols
          .map((row) => row.read<String>('name'))
          .toSet();
      if (!contentColNames.contains('type') ||
          !contentColNames.contains('region') ||
          contentColNames.contains('slug')) {
        return false;
      }

      final catCols = await customSelect(
        "PRAGMA table_info('categories')",
      ).get();
      final catIdCol = catCols
          .where((row) => row.read<String>('name') == 'id')
          .firstOrNull;
      if (catIdCol == null ||
          catIdCol.read<String>('type').toUpperCase() != 'INTEGER') {
        return false;
      }

      final variantCols = await customSelect(
        "PRAGMA table_info('content_variants')",
      ).get();
      final variantColNames = variantCols
          .map((row) => row.read<String>('name'))
          .toSet();
      if (!variantColNames.contains('region') ||
          variantColNames.contains('language_code')) {
        return false;
      }

      final countExpr = contentEntries.id.count();
      final count = await (selectOnly(contentEntries)..addColumns([countExpr]))
          .map((row) => row.read(countExpr) ?? 0)
          .getSingle();

      return count > 0;
    } catch (_) {
      return false;
    }
  }
}
