import 'package:drift/drift.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

abstract class ContentLocalDataSource {
  Stream<List<CategoryEntity>> watchCategories();

  Stream<List<ContentEntity>> watchContents({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  });

  Stream<ContentDetailEntity?> watchContentDetail(int contentId);

  Stream<ContentDetailEntity?> watchDailyContent({DateTime? date});

  Future<void> toggleFavorite(int contentId);

  Future<void> setFavorite(int contentId, {required bool isFavorite});

  Future<void> clearAllFavorites();
}

class ContentLocalDataSourceImpl implements ContentLocalDataSource {
  final AppDatabase _db;

  const ContentLocalDataSourceImpl({required AppDatabase database})
    : _db = database;

  @override
  Stream<List<CategoryEntity>> watchCategories() {
    final ctEn = _db.alias(_db.categoryTranslations, 'ct_en');
    final ctAr = _db.alias(_db.categoryTranslations, 'ct_ar');

    final query = _db.select(_db.categories).join([
      leftOuterJoin(
        ctEn,
        ctEn.categoryId.equalsExp(_db.categories.id) &
            ctEn.languageCode.equals('en'),
      ),
      leftOuterJoin(
        ctAr,
        ctAr.categoryId.equalsExp(_db.categories.id) &
            ctAr.languageCode.equals('ar'),
      ),
    ])..orderBy([OrderingTerm.asc(_db.categories.displayOrder)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final cat = row.readTable(_db.categories);
        final en = row.readTableOrNull(ctEn);
        final ar = row.readTableOrNull(ctAr);
        return CategoryEntity(
          id: cat.id,
          displayOrder: cat.displayOrder,
          englishName: en?.name ?? cat.id.toString(),
          arabicName: ar?.name ?? en?.name ?? cat.id.toString(),
          englishDescription: en?.description,
          arabicDescription: ar?.description,
        );
      }).toList();
    });
  }

  @override
  Stream<List<ContentEntity>> watchContents({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  }) {
    final ctEn = _db.alias(_db.contentTranslations, 'it_en');
    final ctAr = _db.alias(_db.contentTranslations, 'it_ar');
    final exFirst = _db.alias(_db.examples, 'ex_first');
    final etEn = _db.alias(_db.exampleTranslations, 'et_en');
    final etAr = _db.alias(_db.exampleTranslations, 'et_ar');

    final joins = <Join>[
      leftOuterJoin(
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
        exFirst,
        exFirst.contentId.equalsExp(_db.contentEntries.id) &
            exFirst.displayOrder.equals(1),
      ),
      leftOuterJoin(
        etEn,
        etEn.exampleId.equalsExp(exFirst.id) & etEn.languageCode.equals('en'),
      ),
      leftOuterJoin(
        etAr,
        etAr.exampleId.equalsExp(exFirst.id) & etAr.languageCode.equals('ar'),
      ),
      if (favoritesOnly)
        innerJoin(
          _db.favoriteContents,
          _db.favoriteContents.contentId.equalsExp(_db.contentEntries.id),
        )
      else
        leftOuterJoin(
          _db.favoriteContents,
          _db.favoriteContents.contentId.equalsExp(_db.contentEntries.id),
        ),
      if (categoryId != null)
        innerJoin(
          _db.contentCategories,
          _db.contentCategories.contentId.equalsExp(_db.contentEntries.id) &
              _db.contentCategories.categoryId.equals(categoryId),
          useColumns: false,
        ),
    ];

    final flashcardMatch = _db.selectOnly(_db.flashcardGroupItems)
      ..addColumns([_db.flashcardGroupItems.id])
      ..where(
        _db.flashcardGroupItems.contentId.equalsExp(_db.contentEntries.id),
      );
    final isInFlashcardsExpr = existsQuery(flashcardMatch);

    final statement = _db.select(_db.contentEntries).join(joins)
      ..addColumns([isInFlashcardsExpr]);

    if (type != null) {
      statement.where(_db.contentEntries.type.equals(type.dbValue));
    }
    if (region != null) {
      statement.where(_db.contentEntries.region.isIn(region.filterDbValues));
    }

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      final variantMatch = _db.selectOnly(_db.contentVariants)
        ..addColumns([_db.contentVariants.id])
        ..where(
          _db.contentVariants.contentId.equalsExp(_db.contentEntries.id) &
              _db.contentVariants.variantText.contains(trimmed),
        );

      statement.where(
        ctEn.textValue.contains(trimmed) |
            ctAr.textValue.contains(trimmed) |
            existsQuery(variantMatch),
      );
    }

    statement.orderBy(_orderTermsFor(sortOption, ctEn));
    statement.limit(limit);

    return statement.watch().map((rows) {
      return rows.map((row) {
        final entry = row.readTable(_db.contentEntries);
        final en = row.readTableOrNull(ctEn);
        final ar = row.readTableOrNull(ctAr);
        final exEn = row.readTableOrNull(etEn);
        final exAr = row.readTableOrNull(etAr);
        final fav = row.readTableOrNull(_db.favoriteContents);

        return ContentEntity(
          id: entry.id,
          englishText: en?.textValue ?? '',
          arabicText: ar?.textValue ?? '',
          englishExample: exEn?.sentence,
          arabicExample: exAr?.sentence,
          type: ContentType.fromDb(entry.type),
          region: ContentRegion.fromDb(entry.region),
          isFavorite: fav != null,
          isInFlashcards: row.read(isInFlashcardsExpr) ?? false,
        );
      }).toList();
    });
  }

  List<OrderingTerm> _orderTermsFor(
    ContentSortOption sortOption,
    $ContentTranslationsTable ctEn,
  ) {
    final alphabeticalAsc = OrderingTerm.asc(
      ctEn.textValue.collate(Collate.noCase),
    );

    return switch (sortOption) {
      ContentSortOption.aToZ => [
        alphabeticalAsc,
        OrderingTerm.asc(_db.contentEntries.id),
      ],
      ContentSortOption.zToA => [
        OrderingTerm.desc(ctEn.textValue.collate(Collate.noCase)),
        OrderingTerm.asc(_db.contentEntries.id),
      ],
      ContentSortOption.mostPopular => [
        OrderingTerm.asc(
          _db.contentEntries.popularityScore,
          nulls: NullsOrder.last,
        ),
        alphabeticalAsc,
        OrderingTerm.asc(_db.contentEntries.id),
      ],
      ContentSortOption.leastPopular => [
        OrderingTerm.desc(
          _db.contentEntries.popularityScore,
          nulls: NullsOrder.last,
        ),
        alphabeticalAsc,
        OrderingTerm.asc(_db.contentEntries.id),
      ],
    };
  }

  @override
  Stream<ContentDetailEntity?> watchContentDetail(int contentId) {
    final ctEn = _db.alias(_db.contentTranslations, 'it_en');
    final ctAr = _db.alias(_db.contentTranslations, 'it_ar');

    final baseQuery = _db.select(_db.contentEntries).join([
      leftOuterJoin(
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
        _db.favoriteContents,
        _db.favoriteContents.contentId.equalsExp(_db.contentEntries.id),
      ),
    ])..where(_db.contentEntries.id.equals(contentId));

    return baseQuery.watchSingleOrNull().asyncMap((baseRow) async {
      if (baseRow == null) return null;

      final entry = baseRow.readTable(_db.contentEntries);
      final en = baseRow.readTableOrNull(ctEn);
      final ar = baseRow.readTableOrNull(ctAr);
      final fav = baseRow.readTableOrNull(_db.favoriteContents);

      final definitions = await _fetchDefinitions(contentId);
      final examples = await _fetchExamples(contentId);
      final categories = await _fetchCategories(contentId);
      final variants = await _fetchVariants(contentId);

      return ContentDetailEntity(
        id: entry.id,
        englishText: en?.textValue ?? '',
        arabicText: ar?.textValue ?? '',
        englishNotes: en?.notes,
        arabicNotes: ar?.notes,
        type: ContentType.fromDb(entry.type),
        region: ContentRegion.fromDb(entry.region),
        variants: variants,
        definitions: definitions,
        examples: examples,
        categories: categories,
        isFavorite: fav != null,
      );
    });
  }

  Future<List<ContentDefinitionEntity>> _fetchDefinitions(int contentId) async {
    final dtEn = _db.alias(_db.definitionTranslations, 'dt_en');
    final dtAr = _db.alias(_db.definitionTranslations, 'dt_ar');

    final query =
        _db.select(_db.definitions).join([
            leftOuterJoin(
              dtEn,
              dtEn.definitionId.equalsExp(_db.definitions.id) &
                  dtEn.languageCode.equals('en'),
            ),
            leftOuterJoin(
              dtAr,
              dtAr.definitionId.equalsExp(_db.definitions.id) &
                  dtAr.languageCode.equals('ar'),
            ),
          ])
          ..where(_db.definitions.contentId.equals(contentId))
          ..orderBy([OrderingTerm.asc(_db.definitions.displayOrder)]);

    final rows = await query.get();
    return rows.map((row) {
      final def = row.readTable(_db.definitions);
      final en = row.readTableOrNull(dtEn);
      final ar = row.readTableOrNull(dtAr);
      return ContentDefinitionEntity(
        id: def.id,
        displayOrder: def.displayOrder,
        englishMeaning: en?.meaning ?? '',
        arabicMeaning: ar?.meaning ?? '',
      );
    }).toList();
  }

  Future<List<ContentExampleEntity>> _fetchExamples(int contentId) async {
    final etEn = _db.alias(_db.exampleTranslations, 'et_en');
    final etAr = _db.alias(_db.exampleTranslations, 'et_ar');

    final query =
        _db.select(_db.examples).join([
            leftOuterJoin(
              etEn,
              etEn.exampleId.equalsExp(_db.examples.id) &
                  etEn.languageCode.equals('en'),
            ),
            leftOuterJoin(
              etAr,
              etAr.exampleId.equalsExp(_db.examples.id) &
                  etAr.languageCode.equals('ar'),
            ),
          ])
          ..where(_db.examples.contentId.equals(contentId))
          ..orderBy([OrderingTerm.asc(_db.examples.displayOrder)]);

    final rows = await query.get();
    return rows.map((row) {
      final ex = row.readTable(_db.examples);
      final en = row.readTableOrNull(etEn);
      final ar = row.readTableOrNull(etAr);
      return ContentExampleEntity(
        id: ex.id,
        definitionId: ex.definitionId,
        displayOrder: ex.displayOrder,
        englishSentence: en?.sentence ?? '',
        arabicSentence: ar?.sentence ?? '',
      );
    }).toList();
  }

  Future<List<CategoryEntity>> _fetchCategories(int contentId) async {
    final ctEn = _db.alias(_db.categoryTranslations, 'ct_en');
    final ctAr = _db.alias(_db.categoryTranslations, 'ct_ar');

    final query = _db.select(_db.categories).join([
      innerJoin(
        _db.contentCategories,
        _db.contentCategories.categoryId.equalsExp(_db.categories.id) &
            _db.contentCategories.contentId.equals(contentId),
        useColumns: false,
      ),
      leftOuterJoin(
        ctEn,
        ctEn.categoryId.equalsExp(_db.categories.id) &
            ctEn.languageCode.equals('en'),
      ),
      leftOuterJoin(
        ctAr,
        ctAr.categoryId.equalsExp(_db.categories.id) &
            ctAr.languageCode.equals('ar'),
      ),
    ])..orderBy([OrderingTerm.asc(_db.categories.displayOrder)]);

    final rows = await query.get();
    return rows.map((row) {
      final cat = row.readTable(_db.categories);
      final en = row.readTableOrNull(ctEn);
      final ar = row.readTableOrNull(ctAr);
      return CategoryEntity(
        id: cat.id,
        displayOrder: cat.displayOrder,
        englishName: en?.name ?? cat.id.toString(),
        arabicName: ar?.name ?? en?.name ?? cat.id.toString(),
        englishDescription: en?.description,
        arabicDescription: ar?.description,
      );
    }).toList();
  }

  Future<List<ContentVariantEntity>> _fetchVariants(int contentId) async {
    final rows =
        await (_db.select(_db.contentVariants)
              ..where((t) => t.contentId.equals(contentId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();

    return rows
        .map(
          (row) => ContentVariantEntity(
            id: row.id,
            variantText: row.variantText,
            region: ContentRegion.fromNullableDb(row.region),
          ),
        )
        .toList();
  }

  @override
  Stream<ContentDetailEntity?> watchDailyContent({DateTime? date}) async* {
    final rows =
        await (_db.selectOnly(_db.contentEntries)
              ..addColumns([_db.contentEntries.id])
              ..orderBy([OrderingTerm.asc(_db.contentEntries.id)]))
            .get();

    final ids = rows
        .map((row) => row.read(_db.contentEntries.id))
        .whereType<int>()
        .toList();

    if (ids.isEmpty) {
      yield null;
      return;
    }

    final targetDate = date ?? DateTime.now();
    final daySeed = DateTime.utc(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    ).difference(DateTime.utc(2024, 1, 1)).inDays.abs();

    final pickedId = ids[daySeed % ids.length];
    yield* watchContentDetail(pickedId);
  }

  @override
  Future<void> toggleFavorite(int contentId) async {
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.favoriteContents,
      )..where((t) => t.contentId.equals(contentId))).getSingleOrNull();

      if (existing != null) {
        await (_db.delete(
          _db.favoriteContents,
        )..where((t) => t.contentId.equals(contentId))).go();
      } else {
        await _db
            .into(_db.favoriteContents)
            .insertOnConflictUpdate(
              FavoriteContentsCompanion.insert(contentId: Value(contentId)),
            );
      }
    });
  }

  @override
  Future<void> setFavorite(int contentId, {required bool isFavorite}) async {
    if (isFavorite) {
      await _db
          .into(_db.favoriteContents)
          .insertOnConflictUpdate(
            FavoriteContentsCompanion.insert(contentId: Value(contentId)),
          );
    } else {
      await (_db.delete(
        _db.favoriteContents,
      )..where((t) => t.contentId.equals(contentId))).go();
    }
  }

  @override
  Future<void> clearAllFavorites() async {
    await _db.delete(_db.favoriteContents).go();
  }
}
