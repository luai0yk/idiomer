import 'dart:math';

import 'package:drift/drift.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_assignment_result.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';

class DuplicateFlashcardGroupException implements Exception {
  final String name;

  const DuplicateFlashcardGroupException(this.name);

  @override
  String toString() => 'DuplicateFlashcardGroupException: $name';
}

class EmptyFlashcardGroupNameException implements Exception {
  const EmptyFlashcardGroupNameException();
}

abstract class FlashcardsLocalDataSource {
  Stream<List<FlashcardGroupEntity>> watchGroups();

  Stream<FlashcardGroupEntity?> watchGroup(int groupId);

  Stream<List<ContentEntity>> watchGroupContents(int groupId);

  Future<List<ContentDetailEntity>> getGroupStudyCards(int groupId);

  Stream<List<FlashcardGroupEntity>> watchGroupsForContent(int contentId);

  Future<FlashcardGroupEntity> createGroup({
    required String name,
    int? categoryId,
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  });

  Future<void> renameGroup({required int groupId, required String newName});

  Future<void> deleteGroup(int groupId);

  Future<void> clearAllGroups();

  Future<bool> addContentToGroup({
    required int groupId,
    required int contentId,
  });

  Future<FlashcardAssignmentResult> addContentToDefaultCategoryGroup({
    required int contentId,
    required String groupName,
    int? categoryId,
  });

  Future<void> moveContentToGroup({
    required int contentId,
    required int fromGroupId,
    required int toGroupId,
  });

  Future<void> removeContentFromGroup({
    required int groupId,
    required int contentId,
  });
}

class FlashcardsLocalDataSourceImpl implements FlashcardsLocalDataSource {
  final AppDatabase _db;
  final ContentLocalDataSource _contentLocalDataSource;
  final Random _random;

  FlashcardsLocalDataSourceImpl({
    required AppDatabase database,
    required ContentLocalDataSource contentLocalDataSource,
    Random? random,
  }) : _db = database,
       _contentLocalDataSource = contentLocalDataSource,
       _random = random ?? Random();

  @override
  Stream<List<FlashcardGroupEntity>> watchGroups() {
    final countExpr = _db.flashcardGroupItems.id.count();

    final query =
        _db.select(_db.flashcardGroups).join([
            leftOuterJoin(
              _db.flashcardGroupItems,
              _db.flashcardGroupItems.groupId.equalsExp(_db.flashcardGroups.id),
            ),
          ])
          ..addColumns([countExpr])
          ..groupBy([_db.flashcardGroups.id])
          ..orderBy([
            OrderingTerm.desc(_db.flashcardGroups.updatedAt),
            OrderingTerm.asc(_db.flashcardGroups.name),
          ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final group = row.readTable(_db.flashcardGroups);
        final count = row.read(countExpr) ?? 0;
        return _mapGroup(group, count);
      }).toList();
    });
  }

  @override
  Stream<FlashcardGroupEntity?> watchGroup(int groupId) {
    final countExpr = _db.flashcardGroupItems.id.count();

    final query =
        _db.select(_db.flashcardGroups).join([
            leftOuterJoin(
              _db.flashcardGroupItems,
              _db.flashcardGroupItems.groupId.equalsExp(_db.flashcardGroups.id),
            ),
          ])
          ..addColumns([countExpr])
          ..where(_db.flashcardGroups.id.equals(groupId))
          ..groupBy([_db.flashcardGroups.id]);

    return query.watchSingleOrNull().map((row) {
      if (row == null) return null;
      final group = row.readTable(_db.flashcardGroups);
      final count = row.read(countExpr) ?? 0;
      return _mapGroup(group, count);
    });
  }

  @override
  Stream<List<ContentEntity>> watchGroupContents(int groupId) {
    final ctEn = _db.alias(_db.contentTranslations, 'it_en');
    final ctAr = _db.alias(_db.contentTranslations, 'it_ar');
    final exFirst = _db.alias(_db.examples, 'ex_first');
    final etEn = _db.alias(_db.exampleTranslations, 'et_en');
    final etAr = _db.alias(_db.exampleTranslations, 'et_ar');

    final query =
        _db.select(_db.flashcardGroupItems).join([
            innerJoin(
              _db.contentEntries,
              _db.contentEntries.id.equalsExp(
                _db.flashcardGroupItems.contentId,
              ),
            ),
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
              etEn.exampleId.equalsExp(exFirst.id) &
                  etEn.languageCode.equals('en'),
            ),
            leftOuterJoin(
              etAr,
              etAr.exampleId.equalsExp(exFirst.id) &
                  etAr.languageCode.equals('ar'),
            ),
            leftOuterJoin(
              _db.favoriteContents,
              _db.favoriteContents.contentId.equalsExp(_db.contentEntries.id),
            ),
          ])
          ..where(_db.flashcardGroupItems.groupId.equals(groupId))
          ..orderBy([
            OrderingTerm.desc(_db.flashcardGroupItems.createdAt),
            OrderingTerm.asc(ctEn.textValue),
          ]);

    return query.watch().map((rows) {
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
          isInFlashcards: true,
        );
      }).toList();
    });
  }

  @override
  Future<List<ContentDetailEntity>> getGroupStudyCards(int groupId) async {
    final items =
        await (_db.select(_db.flashcardGroupItems)
              ..where((t) => t.groupId.equals(groupId))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();

    final cards = <ContentDetailEntity>[];
    for (final item in items) {
      final detail = await _contentLocalDataSource
          .watchContentDetail(item.contentId)
          .first;
      if (detail != null) {
        cards.add(detail);
      }
    }
    return cards;
  }

  @override
  Stream<List<FlashcardGroupEntity>> watchGroupsForContent(int contentId) {
    final query =
        _db.select(_db.flashcardGroups).join([
          innerJoin(
            _db.flashcardGroupItems,
            _db.flashcardGroupItems.groupId.equalsExp(_db.flashcardGroups.id) &
                _db.flashcardGroupItems.contentId.equals(contentId),
            useColumns: false,
          ),
        ])..orderBy([
          OrderingTerm.desc(_db.flashcardGroups.updatedAt),
          OrderingTerm.asc(_db.flashcardGroups.name),
        ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final group = row.readTable(_db.flashcardGroups);
        return _mapGroup(group, 0);
      }).toList();
    });
  }

  @override
  Future<FlashcardGroupEntity> createGroup({
    required String name,
    int? categoryId,
    int fillContentCount = 0,
    int? fillCategoryId,
    ContentType? fillType,
    ContentRegion? fillRegion,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const EmptyFlashcardGroupNameException();
    }

    return _db.transaction(() async {
      final existing = await _findGroupByNameIgnoreCase(trimmed);
      if (existing != null) {
        throw DuplicateFlashcardGroupException(trimmed);
      }

      final now = DateTime.now();
      final id = await _db
          .into(_db.flashcardGroups)
          .insert(
            FlashcardGroupsCompanion.insert(
              name: trimmed,
              categoryId: Value(categoryId),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      var addedCount = 0;
      if (fillContentCount > 0) {
        final idQuery = _db.selectOnly(_db.contentEntries)
          ..addColumns([_db.contentEntries.id]);
        if (fillCategoryId != null) {
          idQuery.join([
            innerJoin(
              _db.contentCategories,
              _db.contentCategories.contentId.equalsExp(_db.contentEntries.id) &
                  _db.contentCategories.categoryId.equals(fillCategoryId),
              useColumns: false,
            ),
          ]);
        }
        if (fillType != null) {
          idQuery.where(_db.contentEntries.type.equals(fillType.dbValue));
        }
        if (fillRegion != null) {
          idQuery.where(
            _db.contentEntries.region.isIn(fillRegion.filterDbValues),
          );
        }

        final rows = await idQuery.get();
        final candidateIds =
            rows
                .map((r) => r.read(_db.contentEntries.id))
                .whereType<int>()
                .toSet()
                .toList()
              ..shuffle(_random);

        final pickedIds = candidateIds.take(fillContentCount).toList();
        for (final contentId in pickedIds) {
          await _db
              .into(_db.flashcardGroupItems)
              .insert(
                FlashcardGroupItemsCompanion.insert(
                  groupId: id,
                  contentId: contentId,
                ),
              );
        }
        addedCount = pickedIds.length;
      }

      final created = await (_db.select(
        _db.flashcardGroups,
      )..where((t) => t.id.equals(id))).getSingle();
      return _mapGroup(created, addedCount);
    });
  }

  @override
  Future<void> renameGroup({
    required int groupId,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      throw const EmptyFlashcardGroupNameException();
    }

    await _db.transaction(() async {
      final existing = await _findGroupByNameIgnoreCase(trimmed);
      if (existing != null && existing.id != groupId) {
        throw DuplicateFlashcardGroupException(trimmed);
      }

      await (_db.update(
        _db.flashcardGroups,
      )..where((t) => t.id.equals(groupId))).write(
        FlashcardGroupsCompanion(
          name: Value(trimmed),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  @override
  Future<void> deleteGroup(int groupId) async {
    await (_db.delete(
      _db.flashcardGroups,
    )..where((t) => t.id.equals(groupId))).go();
  }

  @override
  Future<void> clearAllGroups() async {
    await _db.transaction(() async {
      await _db.delete(_db.flashcardGroupItems).go();
      await _db.delete(_db.flashcardGroups).go();
    });
  }

  @override
  Future<bool> addContentToGroup({
    required int groupId,
    required int contentId,
  }) async {
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.flashcardGroupItems)..where(
                (t) =>
                    t.groupId.equals(groupId) & t.contentId.equals(contentId),
              ))
              .getSingleOrNull();

      if (existing != null) {
        return false;
      }

      await _db
          .into(_db.flashcardGroupItems)
          .insert(
            FlashcardGroupItemsCompanion.insert(
              groupId: groupId,
              contentId: contentId,
            ),
          );
      await _touchGroup(groupId);
      return true;
    });
  }

  @override
  Future<FlashcardAssignmentResult> addContentToDefaultCategoryGroup({
    required int contentId,
    required String groupName,
    int? categoryId,
  }) async {
    final resolvedName = groupName.trim().isEmpty
        ? 'General'
        : groupName.trim();

    return _db.transaction(() async {
      FlashcardGroup? group;

      if (categoryId != null) {
        group = await (_db.select(
          _db.flashcardGroups,
        )..where((t) => t.categoryId.equals(categoryId))).getSingleOrNull();
      }

      group ??= await _findGroupByNameIgnoreCase(resolvedName);

      if (group == null) {
        final now = DateTime.now();
        final newGroupId = await _db
            .into(_db.flashcardGroups)
            .insert(
              FlashcardGroupsCompanion.insert(
                name: resolvedName,
                categoryId: Value(categoryId),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
            );
        group = await (_db.select(
          _db.flashcardGroups,
        )..where((t) => t.id.equals(newGroupId))).getSingle();
      }

      final existingItem =
          await (_db.select(_db.flashcardGroupItems)..where(
                (t) =>
                    t.groupId.equals(group!.id) & t.contentId.equals(contentId),
              ))
              .getSingleOrNull();

      var wasAdded = false;
      if (existingItem == null) {
        await _db
            .into(_db.flashcardGroupItems)
            .insert(
              FlashcardGroupItemsCompanion.insert(
                groupId: group.id,
                contentId: contentId,
              ),
            );
        await _touchGroup(group.id);
        wasAdded = true;
      }

      final count = await _countGroupItems(group.id);
      return FlashcardAssignmentResult(
        group: _mapGroup(group, count),
        wasAdded: wasAdded,
      );
    });
  }

  @override
  Future<void> moveContentToGroup({
    required int contentId,
    required int fromGroupId,
    required int toGroupId,
  }) async {
    if (fromGroupId == toGroupId) return;

    await _db.transaction(() async {
      final targetExisting =
          await (_db.select(_db.flashcardGroupItems)..where(
                (t) =>
                    t.groupId.equals(toGroupId) & t.contentId.equals(contentId),
              ))
              .getSingleOrNull();

      if (targetExisting == null) {
        await _db
            .into(_db.flashcardGroupItems)
            .insert(
              FlashcardGroupItemsCompanion.insert(
                groupId: toGroupId,
                contentId: contentId,
              ),
            );
      }

      await (_db.delete(_db.flashcardGroupItems)..where(
            (t) =>
                t.groupId.equals(fromGroupId) & t.contentId.equals(contentId),
          ))
          .go();

      await _touchGroup(fromGroupId);
      await _touchGroup(toGroupId);
    });
  }

  @override
  Future<void> removeContentFromGroup({
    required int groupId,
    required int contentId,
  }) async {
    await _db.transaction(() async {
      await (_db.delete(_db.flashcardGroupItems)..where(
            (t) => t.groupId.equals(groupId) & t.contentId.equals(contentId),
          ))
          .go();
      await _touchGroup(groupId);
    });
  }

  Future<FlashcardGroup?> _findGroupByNameIgnoreCase(String name) {
    final normalized = name.trim().toLowerCase();
    return (_db.select(
      _db.flashcardGroups,
    )..where((t) => t.name.lower().equals(normalized))).getSingleOrNull();
  }

  Future<void> _touchGroup(int groupId) async {
    await (_db.update(_db.flashcardGroups)..where((t) => t.id.equals(groupId)))
        .write(FlashcardGroupsCompanion(updatedAt: Value(DateTime.now())));
  }

  Future<int> _countGroupItems(int groupId) async {
    final countExpr = _db.flashcardGroupItems.id.count();
    final row =
        await (_db.selectOnly(_db.flashcardGroupItems)
              ..addColumns([countExpr])
              ..where(_db.flashcardGroupItems.groupId.equals(groupId)))
            .getSingle();
    return row.read(countExpr) ?? 0;
  }

  FlashcardGroupEntity _mapGroup(FlashcardGroup row, int count) {
    return FlashcardGroupEntity(
      id: row.id,
      name: row.name,
      categoryId: row.categoryId,
      contentCount: count,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
