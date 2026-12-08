import 'package:drift/drift.dart';

/// Supported UI/content languages stored in `languages`.
class Languages extends Table {
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get direction => text()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}

/// Idiom categories ordered by `display_order`.
class Categories extends Table {
  IntColumn get id => integer()();
  IntColumn get displayOrder => integer().unique()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id >= 1)'];
}

/// Localized category names and descriptions.
@TableIndex(
  name: 'idx_category_translations_lang',
  columns: {#languageCode, #categoryId},
)
class CategoryTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(
    Categories,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get languageCode => text().references(
    Languages,
    #code,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {categoryId, languageCode},
    {languageCode, name},
  ];
}

/// Root idiom records.
@TableIndex(name: 'idx_idioms_popularity_score', columns: {#popularityScore})
@TableIndex(
  name: 'idx_idioms_type_region',
  columns: {#type, #region, #popularityScore},
)
class Idioms extends Table {
  IntColumn get id => integer()();
  IntColumn get popularityScore => integer().nullable()();
  TextColumn get type => text().withDefault(const Constant('idiom'))();
  TextColumn get region => text().withDefault(const Constant('both'))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (popularity_score BETWEEN 1 AND 100)',
    "CHECK (type IN ('idiom', 'slang', 'expression', 'proverb'))",
    "CHECK (region IN ('us', 'uk', 'both'))",
  ];
}

/// Alternative English surface phrasings for an idiom with optional region.
@TableIndex(name: 'idx_idiom_variants_idiom_id', columns: {#idiomId})
class IdiomVariants extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get idiomId => integer().references(
    Idioms,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get variantText => text()();
  TextColumn get region => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idiomId, variantText},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK (region IS NULL OR region IN ('us', 'uk', 'both'))",
  ];
}

/// Localized idiom text and optional usage notes.
class IdiomTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get idiomId => integer().references(
    Idioms,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get languageCode => text().references(
    Languages,
    #code,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get textValue => text().named('text')();
  TextColumn get notes => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idiomId, languageCode},
  ];
}

/// Ordered definitions belonging to an idiom.
class Definitions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get idiomId => integer().references(
    Idioms,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  IntColumn get displayOrder => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idiomId, displayOrder},
  ];
}

/// Localized meanings for a definition.
class DefinitionTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get definitionId => integer().references(
    Definitions,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get languageCode => text().references(
    Languages,
    #code,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get meaning => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {definitionId, languageCode},
  ];
}

/// Ordered usage examples belonging to an idiom (and optionally a definition).
class Examples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get idiomId => integer().references(
    Idioms,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  IntColumn get definitionId => integer().nullable().references(
    Definitions,
    #id,
    onDelete: KeyAction.setNull,
    onUpdate: KeyAction.cascade,
  )();
  IntColumn get displayOrder => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {idiomId, displayOrder},
  ];
}

/// Localized example sentences.
class ExampleTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exampleId => integer().references(
    Examples,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get languageCode => text().references(
    Languages,
    #code,
    onDelete: KeyAction.restrict,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get sentence => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {exampleId, languageCode},
  ];
}

/// Many-to-many join table linking idioms and categories.
@TableIndex(
  name: 'idx_idiom_categories_category_idiom',
  columns: {#categoryId, #idiomId},
)
class IdiomCategories extends Table {
  IntColumn get idiomId => integer().references(
    Idioms,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  IntColumn get categoryId => integer().references(
    Categories,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();

  @override
  Set<Column<Object>> get primaryKey => {idiomId, categoryId};
}

/// User-saved favourite idioms persisted inside the local SQLite database.
class FavoriteIdioms extends Table {
  IntColumn get idiomId => integer().references(
    Idioms,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {idiomId};
}
