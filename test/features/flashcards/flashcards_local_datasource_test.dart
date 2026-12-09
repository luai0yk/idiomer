import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/flashcards/data/datasources/flashcards_local_datasource.dart';

import '../content/content_local_datasource_test.dart';
import '../quiz/quiz_test.dart';

void main() {
  late AppDatabase db;
  late ContentLocalDataSourceImpl contentDataSource;
  late FlashcardsLocalDataSourceImpl flashcardsDataSource;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedTestDatabase(db);
    contentDataSource = ContentLocalDataSourceImpl(database: db);
    flashcardsDataSource = FlashcardsLocalDataSourceImpl(
      database: db,
      contentLocalDataSource: contentDataSource,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('supports group CRUD and prevents duplicate group names', () async {
    final created = await flashcardsDataSource.createGroup(name: 'Daily Life');
    expect(created.name, 'Daily Life');
    expect(created.contentCount, 0);

    await expectLater(
      () => flashcardsDataSource.createGroup(name: '  daily life  '),
      throwsA(isA<DuplicateFlashcardGroupException>()),
    );

    await flashcardsDataSource.renameGroup(
      groupId: created.id,
      newName: 'Social Idioms',
    );
    final updated = await flashcardsDataSource.watchGroup(created.id).first;
    expect(updated?.name, 'Social Idioms');

    await flashcardsDataSource.deleteGroup(created.id);
    final afterDelete = await flashcardsDataSource.watchGroups().first;
    expect(afterDelete, isEmpty);
  });

  test(
    'prevents duplicate content entries within the same group at both app and DB levels',
    () async {
      final group = await flashcardsDataSource.createGroup(name: 'Work');
      final otherGroup = await flashcardsDataSource.createGroup(name: 'Travel');

      final firstInsert = await flashcardsDataSource.addContentToGroup(
        groupId: group.id,
        contentId: 1,
      );
      expect(firstInsert, isTrue);

      // Datasource ignores duplicate gracefully and keeps count at 1.
      final duplicateInsert = await flashcardsDataSource.addContentToGroup(
        groupId: group.id,
        contentId: 1,
      );
      expect(duplicateInsert, isFalse);

      final itemsInGroup = await flashcardsDataSource
          .watchGroupContents(group.id)
          .first;
      expect(itemsInGroup.length, 1);

      // Raw Drift insert also fails due to UNIQUE(group_id, content_id).
      await expectLater(
        () => db
            .into(db.flashcardGroupItems)
            .insert(
              FlashcardGroupItemsCompanion.insert(
                groupId: group.id,
                contentId: 1,
              ),
            ),
        throwsException,
      );

      // Same content CAN be added to a different group.
      final insertOther = await flashcardsDataSource.addContentToGroup(
        groupId: otherGroup.id,
        contentId: 1,
      );
      expect(insertOther, isTrue);
    },
  );

  test(
    'addContentToDefaultCategoryGroup creates category group if missing and avoids duplicates',
    () async {
      final first = await flashcardsDataSource.addContentToDefaultCategoryGroup(
        contentId: 1,
        groupName: 'Daily Life',
        categoryId: 1,
      );
      expect(first.wasAdded, isTrue);
      expect(first.group.name, 'Daily Life');
      expect(first.group.categoryId, 1);
      expect(first.group.contentCount, 1);

      final second = await flashcardsDataSource
          .addContentToDefaultCategoryGroup(
            contentId: 1,
            groupName: 'Daily Life',
            categoryId: 1,
          );
      expect(second.wasAdded, isFalse);
      expect(second.group.id, first.group.id);
      expect(second.group.contentCount, 1);
    },
  );

  test('moveContentToGroup moves item without creating duplicates', () async {
    final source = await flashcardsDataSource.createGroup(name: 'Source');
    final target = await flashcardsDataSource.createGroup(name: 'Target');

    await flashcardsDataSource.addContentToGroup(
      groupId: source.id,
      contentId: 1,
    );
    await flashcardsDataSource.addContentToGroup(
      groupId: source.id,
      contentId: 2,
    );
    // Pre-populate target with content 2 to verify deduplication on move.
    await flashcardsDataSource.addContentToGroup(
      groupId: target.id,
      contentId: 2,
    );

    await flashcardsDataSource.moveContentToGroup(
      contentId: 2,
      fromGroupId: source.id,
      toGroupId: target.id,
    );

    final sourceItems = await flashcardsDataSource
        .watchGroupContents(source.id)
        .first;
    final targetItems = await flashcardsDataSource
        .watchGroupContents(target.id)
        .first;

    expect(sourceItems.map((e) => e.id).toList(), [1]);
    expect(targetItems.map((e) => e.id).toList(), [2]);
  });

  test('clearAllGroups removes all flashcard groups and items', () async {
    final g1 = await flashcardsDataSource.createGroup(name: 'Group 1');
    final g2 = await flashcardsDataSource.createGroup(name: 'Group 2');
    await flashcardsDataSource.addContentToGroup(groupId: g1.id, contentId: 1);
    await flashcardsDataSource.addContentToGroup(groupId: g2.id, contentId: 2);

    await flashcardsDataSource.clearAllGroups();

    expect(await flashcardsDataSource.watchGroups().first, isEmpty);
    expect(await flashcardsDataSource.watchGroupContents(g1.id).first, isEmpty);
  });

  test(
    'createGroup seeds up to 8 items optionally filtered by category without hijacking default category groups',
    () async {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await seedQuizIdioms(db, total: 12);
      contentDataSource = ContentLocalDataSourceImpl(database: db);
      flashcardsDataSource = FlashcardsLocalDataSourceImpl(
        database: db,
        contentLocalDataSource: contentDataSource,
      );

      // Seed category links for first 5 items into a dedicated 'travel' category (id 13)
      // (1 and 2 are already seeded by seedQuizIdioms).
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(id: const Value(13), displayOrder: 3),
          );
      for (int id = 1; id <= 5; id++) {
        await db
            .into(db.contentCategories)
            .insert(
              ContentCategoriesCompanion.insert(contentId: id, categoryId: 13),
            );
      }

      // Fill from all categories -> picks 8 items.
      final allGroup = await flashcardsDataSource.createGroup(
        name: 'Random 8',
        fillContentCount: 8,
      );
      expect(allGroup.contentCount, 8);
      expect(allGroup.categoryId, isNull);
      expect(
        (await flashcardsDataSource.watchGroupContents(allGroup.id).first)
            .length,
        8,
      );

      // Fill from category 13 (which has 5 items) -> picks all 5 without setting categoryId.
      final catGroup = await flashcardsDataSource.createGroup(
        name: 'Travel Sample',
        fillContentCount: 8,
        fillCategoryId: 13,
      );
      expect(catGroup.contentCount, 5);
      expect(catGroup.categoryId, isNull);
      final catItems = await flashcardsDataSource
          .watchGroupContents(catGroup.id)
          .first;
      expect(catItems.map((e) => e.id).toSet(), {1, 2, 3, 4, 5});

      // Default category group lookup remains unaffected.
      final defaultAssigned = await flashcardsDataSource
          .addContentToDefaultCategoryGroup(
            contentId: 6,
            groupName: 'Travel',
            categoryId: 13,
          );
      expect(defaultAssigned.group.id, isNot(catGroup.id));
      expect(defaultAssigned.group.categoryId, 13);

      // Fill by fillType + fillRegion without category -> matches item 2 (slang + us).
      final slangUsGroup = await flashcardsDataSource.createGroup(
        name: 'US Slang',
        fillContentCount: 8,
        fillType: ContentType.slang,
        fillRegion: ContentRegion.us,
      );
      expect(slangUsGroup.contentCount, 1);
      final slangUsItems = await flashcardsDataSource
          .watchGroupContents(slangUsGroup.id)
          .first;
      expect(slangUsItems.map((e) => e.id).toList(), [2]);
    },
  );
}
