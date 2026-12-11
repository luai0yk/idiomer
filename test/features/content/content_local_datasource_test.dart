import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

Future<void> seedTestDatabase(AppDatabase db) async {
  await db
      .into(db.languages)
      .insert(
        LanguagesCompanion.insert(
          code: 'en',
          name: 'English',
          direction: 'ltr',
        ),
      );
  await db
      .into(db.languages)
      .insert(
        LanguagesCompanion.insert(code: 'ar', name: 'Arabic', direction: 'rtl'),
      );

  await db
      .into(db.categories)
      .insert(CategoriesCompanion.insert(id: const Value(1), displayOrder: 1));
  await db
      .into(db.categories)
      .insert(CategoriesCompanion.insert(id: const Value(2), displayOrder: 2));

  await db
      .into(db.categoryTranslations)
      .insert(
        CategoryTranslationsCompanion.insert(
          categoryId: 1,
          languageCode: 'en',
          name: 'Daily Life',
        ),
      );
  await db
      .into(db.categoryTranslations)
      .insert(
        CategoryTranslationsCompanion.insert(
          categoryId: 1,
          languageCode: 'ar',
          name: 'الحياة اليومية',
        ),
      );
  await db
      .into(db.categoryTranslations)
      .insert(
        CategoryTranslationsCompanion.insert(
          categoryId: 2,
          languageCode: 'en',
          name: 'Business',
        ),
      );
  await db
      .into(db.categoryTranslations)
      .insert(
        CategoryTranslationsCompanion.insert(
          categoryId: 2,
          languageCode: 'ar',
          name: 'الأعمال والتجارة',
        ),
      );

  await db
      .into(db.contentEntries)
      .insert(
        ContentEntriesCompanion.insert(
          id: const Value(1),
          popularityScore: const Value(1),
          type: const Value('idiom'),
          region: const Value('BOTH'),
        ),
      );
  await db
      .into(db.contentEntries)
      .insert(
        ContentEntriesCompanion.insert(
          id: const Value(2),
          popularityScore: const Value(90),
          type: const Value('slang'),
          region: const Value('US'),
        ),
      );

  await db
      .into(db.contentTranslations)
      .insert(
        ContentTranslationsCompanion.insert(
          contentId: 1,
          languageCode: 'en',
          textValue: 'Break the ice',
          notes: const Value('Often used at social gatherings.'),
        ),
      );
  await db
      .into(db.contentTranslations)
      .insert(
        ContentTranslationsCompanion.insert(
          contentId: 1,
          languageCode: 'ar',
          textValue: 'يكسر الجليد',
          notes: const Value('يُستخدم غالباً في اللقاءات الأولى.'),
        ),
      );
  await db
      .into(db.contentTranslations)
      .insert(
        ContentTranslationsCompanion.insert(
          contentId: 2,
          languageCode: 'en',
          textValue: 'Call it a day',
        ),
      );
  await db
      .into(db.contentTranslations)
      .insert(
        ContentTranslationsCompanion.insert(
          contentId: 2,
          languageCode: 'ar',
          textValue: 'ينهي العمل لهذا اليوم',
        ),
      );

  final def1 = await db
      .into(db.definitions)
      .insert(DefinitionsCompanion.insert(contentId: 1));
  final def2 = await db
      .into(db.definitions)
      .insert(DefinitionsCompanion.insert(contentId: 2));

  await db
      .into(db.definitionTranslations)
      .insert(
        DefinitionTranslationsCompanion.insert(
          definitionId: def1,
          languageCode: 'en',
          meaning: 'To start a friendly conversation and relieve tension.',
        ),
      );
  await db
      .into(db.definitionTranslations)
      .insert(
        DefinitionTranslationsCompanion.insert(
          definitionId: def1,
          languageCode: 'ar',
          meaning: 'بدء حديث ودّي وإزالة التوتر.',
        ),
      );
  await db
      .into(db.definitionTranslations)
      .insert(
        DefinitionTranslationsCompanion.insert(
          definitionId: def2,
          languageCode: 'en',
          meaning: 'To stop working for the rest of the day.',
        ),
      );
  await db
      .into(db.definitionTranslations)
      .insert(
        DefinitionTranslationsCompanion.insert(
          definitionId: def2,
          languageCode: 'ar',
          meaning: 'التوقف عن العمل لبقية اليوم.',
        ),
      );

  final ex1 = await db
      .into(db.examples)
      .insert(
        ExamplesCompanion.insert(contentId: 1, definitionId: Value(def1)),
      );
  final ex2 = await db
      .into(db.examples)
      .insert(
        ExamplesCompanion.insert(contentId: 2, definitionId: Value(def2)),
      );

  await db
      .into(db.exampleTranslations)
      .insert(
        ExampleTranslationsCompanion.insert(
          exampleId: ex1,
          languageCode: 'en',
          sentence: 'She told a joke to break the ice.',
        ),
      );
  await db
      .into(db.exampleTranslations)
      .insert(
        ExampleTranslationsCompanion.insert(
          exampleId: ex1,
          languageCode: 'ar',
          sentence: 'ألقت مزحة لكسر الجليد.',
        ),
      );
  await db
      .into(db.exampleTranslations)
      .insert(
        ExampleTranslationsCompanion.insert(
          exampleId: ex2,
          languageCode: 'en',
          sentence: 'We finished the report and decided to call it a day.',
        ),
      );
  await db
      .into(db.exampleTranslations)
      .insert(
        ExampleTranslationsCompanion.insert(
          exampleId: ex2,
          languageCode: 'ar',
          sentence: 'أنهينا التقرير وقررنا إنهاء العمل لهذا اليوم.',
        ),
      );

  await db
      .into(db.contentCategories)
      .insert(ContentCategoriesCompanion.insert(contentId: 1, categoryId: 1));
  await db
      .into(db.contentCategories)
      .insert(ContentCategoriesCompanion.insert(contentId: 2, categoryId: 2));
}

void main() {
  late AppDatabase db;
  late ContentLocalDataSourceImpl dataSource;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedTestDatabase(db);
    dataSource = ContentLocalDataSourceImpl(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  test('verifyReady returns true for seeded database', () async {
    expect(await db.verifyReady(), isTrue);
  });

  test(
    'watchCategories returns localized categories in displayOrder',
    () async {
      final categories = await dataSource.watchCategories().first;

      expect(categories.length, 2);
      expect(categories[0].id, 1);
      expect(categories[0].englishName, 'Daily Life');
      expect(categories[0].arabicName, 'الحياة اليومية');
      expect(categories[1].id, 2);
    },
  );

  test(
    'watchContents filters by search query, category, type, and region',
    () async {
      final all = await dataSource.watchContents().first;
      expect(all.length, 2);

      final searchedEn = await dataSource.watchContents(query: 'Break').first;
      expect(searchedEn.length, 1);
      expect(searchedEn.first.englishText, 'Break the ice');

      final searchedAr = await dataSource.watchContents(query: 'الجليد').first;
      expect(searchedAr.length, 1);
      expect(searchedAr.first.id, 1);

      // Example sentences are excluded from search.
      final exampleOnlyEn = await dataSource.watchContents(query: 'joke').first;
      expect(exampleOnlyEn, isEmpty);
      final exampleOnlyAr = await dataSource.watchContents(query: 'مزحة').first;
      expect(exampleOnlyAr, isEmpty);

      final byCategory = await dataSource.watchContents(categoryId: 2).first;
      expect(byCategory.length, 1);
      expect(byCategory.first.id, 2);
      expect(byCategory.first.type, ContentType.slang);
      expect(byCategory.first.region, ContentRegion.us);

      final byType = await dataSource
          .watchContents(type: ContentType.slang)
          .first;
      expect(byType.map((e) => e.id).toList(), [2]);

      final byRegion = await dataSource
          .watchContents(region: ContentRegion.us)
          .first;
      expect(byRegion.map((e) => e.id).toList(), [2]);
    },
  );

  test(
    'watchContents supports saying type and AU / compound regions with inclusive single-region filtering',
    () async {
      await db
          .into(db.contentEntries)
          .insert(
            ContentEntriesCompanion.insert(
              id: const Value(3),
              type: const Value('saying'),
              region: const Value('AU'),
            ),
          );
      await db
          .into(db.contentEntries)
          .insert(
            ContentEntriesCompanion.insert(
              id: const Value(4),
              type: const Value('idiom'),
              region: const Value('US_UK'),
            ),
          );
      await db
          .into(db.contentEntries)
          .insert(
            ContentEntriesCompanion.insert(
              id: const Value(5),
              type: const Value('proverb'),
              region: const Value('UK_AU'),
            ),
          );

      final sayings = await dataSource
          .watchContents(type: ContentType.saying)
          .first;
      expect(sayings.map((e) => e.id).toList(), [3]);
      expect(sayings.single.type, ContentType.saying);
      expect(sayings.single.region, ContentRegion.au);

      final usMatches = await dataSource
          .watchContents(region: ContentRegion.us)
          .first;
      expect(usMatches.map((e) => e.id).toSet(), {2, 4});

      final ukMatches = await dataSource
          .watchContents(region: ContentRegion.uk)
          .first;
      expect(ukMatches.map((e) => e.id).toSet(), {4, 5});

      final auMatches = await dataSource
          .watchContents(region: ContentRegion.au)
          .first;
      expect(auMatches.map((e) => e.id).toSet(), {3, 5});

      final bothMatches = await dataSource
          .watchContents(region: ContentRegion.both)
          .first;
      expect(bothMatches.map((e) => e.id).toSet(), {1});
    },
  );

  test('favorite mutations update reactive streams immediately', () async {
    final initialFavs = await dataSource
        .watchContents(favoritesOnly: true)
        .first;
    expect(initialFavs, isEmpty);

    await dataSource.toggleFavorite(1);
    final afterAdd = await dataSource.watchContents(favoritesOnly: true).first;
    expect(afterAdd.length, 1);
    expect(afterAdd.first.id, 1);
    expect(afterAdd.first.isFavorite, isTrue);

    final detail = await dataSource.watchContentDetail(1).first;
    expect(detail, isNotNull);
    expect(detail!.isFavorite, isTrue);
    expect(detail.definitions.length, 1);
    expect(detail.examples.length, 1);
    expect(detail.categories.length, 1);
    expect(detail.englishNotes, isNotNull);

    await dataSource.clearAllFavorites();
    final afterClear = await dataSource
        .watchContents(favoritesOnly: true)
        .first;
    expect(afterClear, isEmpty);
  });

  test(
    'watchDailyContent returns deterministic item and updates favorite',
    () async {
      final day1 = DateTime(2026, 11, 25);
      final first = await dataSource.watchDailyContent(date: day1).first;
      final repeat = await dataSource.watchDailyContent(date: day1).first;
      expect(first, isNotNull);
      expect(first!.id, repeat!.id);

      await dataSource.toggleFavorite(first.id);
      final updated = await dataSource.watchDailyContent(date: day1).first;
      expect(updated?.isFavorite, isTrue);
    },
  );

  test(
    'watchContents sorts by aToZ, zToA, mostPopular, and leastPopular',
    () async {
      await db
          .into(db.contentEntries)
          .insert(
            ContentEntriesCompanion.insert(
              id: const Value(3),
              popularityScore: const Value(null),
            ),
          );
      await db
          .into(db.contentTranslations)
          .insert(
            ContentTranslationsCompanion.insert(
              contentId: 3,
              languageCode: 'en',
              textValue: 'apple of my eye',
            ),
          );

      final mostPopular = await dataSource
          .watchContents(sortOption: ContentSortOption.mostPopular)
          .first;
      expect(mostPopular.map((e) => e.id).toList(), [1, 2, 3]);

      final leastPopular = await dataSource
          .watchContents(sortOption: ContentSortOption.leastPopular)
          .first;
      expect(leastPopular.map((e) => e.id).toList(), [2, 1, 3]);

      final aToZ = await dataSource
          .watchContents(sortOption: ContentSortOption.aToZ)
          .first;
      expect(aToZ.map((e) => e.id).toList(), [3, 1, 2]);

      final zToA = await dataSource
          .watchContents(sortOption: ContentSortOption.zToA)
          .first;
      expect(zToA.map((e) => e.id).toList(), [2, 1, 3]);
    },
  );

  test(
    'watchContents searches by content variants without duplicating multi-variant items',
    () async {
      await db
          .into(db.contentVariants)
          .insert(
            ContentVariantsCompanion.insert(
              contentId: 1,
              variantText: 'crack the ice',
              region: const Value('UK'),
            ),
          );
      await db
          .into(db.contentVariants)
          .insert(
            ContentVariantsCompanion.insert(
              contentId: 1,
              variantText: 'melt the ice',
              region: const Value('BOTH'),
            ),
          );

      final detailWithVariants = await dataSource.watchContentDetail(1).first;
      expect(detailWithVariants?.variants.length, 2);
      expect(detailWithVariants?.variants.first.variantText, 'crack the ice');
      expect(detailWithVariants?.variants.first.region, ContentRegion.uk);

      final byVariant = await dataSource.watchContents(query: 'the ice').first;
      expect(byVariant.length, 1);
      expect(byVariant.first.id, 1);

      final byVariantCaseInsensitive = await dataSource
          .watchContents(query: 'CRACK')
          .first;
      expect(byVariantCaseInsensitive.length, 1);
      expect(byVariantCaseInsensitive.first.id, 1);

      await dataSource.setFavorite(1, isFavorite: true);
      final favoriteByVariant = await dataSource
          .watchContents(query: 'melt', favoritesOnly: true)
          .first;
      expect(favoriteByVariant.length, 1);
      expect(favoriteByVariant.first.id, 1);
    },
  );

  test(
    'watchContents reports isInFlashcards without duplicating rows across groups',
    () async {
      final initial = await dataSource.watchContents().first;
      expect(initial.every((e) => !e.isInFlashcards), isTrue);

      final group1Id = await db
          .into(db.flashcardGroups)
          .insert(FlashcardGroupsCompanion.insert(name: 'Group A'));
      final group2Id = await db
          .into(db.flashcardGroups)
          .insert(FlashcardGroupsCompanion.insert(name: 'Group B'));

      await db
          .into(db.flashcardGroupItems)
          .insert(
            FlashcardGroupItemsCompanion.insert(
              groupId: group1Id,
              contentId: 1,
            ),
          );
      await db
          .into(db.flashcardGroupItems)
          .insert(
            FlashcardGroupItemsCompanion.insert(
              groupId: group2Id,
              contentId: 1,
            ),
          );

      final afterAdd = await dataSource.watchContents().first;
      expect(afterAdd.length, 2);
      expect(afterAdd.firstWhere((e) => e.id == 1).isInFlashcards, isTrue);
      expect(afterAdd.firstWhere((e) => e.id == 2).isInFlashcards, isFalse);

      await (db.delete(
        db.flashcardGroups,
      )..where((t) => t.id.equals(group1Id))).go();
      final afterOneDelete = await dataSource.watchContents().first;
      expect(
        afterOneDelete.firstWhere((e) => e.id == 1).isInFlashcards,
        isTrue,
      );

      await (db.delete(
        db.flashcardGroups,
      )..where((t) => t.id.equals(group2Id))).go();
      final afterAllDeleted = await dataSource.watchContents().first;
      expect(
        afterAllDeleted.firstWhere((e) => e.id == 1).isInFlashcards,
        isFalse,
      );
    },
  );
}
