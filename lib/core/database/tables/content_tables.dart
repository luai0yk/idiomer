import 'package:drift/drift.dart';

/// Supported UI/content languages stored in `languages`.
class Languages extends Table {
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get direction => text()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}

/// Content categories ordered by `display_order`.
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

/// Root learning content records (idioms, expressions, slang, proverbs, sayings)
/// backed by the pre-populated `contents` SQLite table.
@DataClassName('ContentEntry')
@TableIndex(name: 'idx_contents_popularity_score', columns: {#popularityScore})
@TableIndex(
  name: 'idx_contents_type_region',
  columns: {#type, #region, #popularityScore},
)
class ContentEntries extends Table {
  @override
  String get tableName => 'contents';

  IntColumn get id => integer()();
  IntColumn get popularityScore => integer().nullable()();
  TextColumn get type => text().withDefault(const Constant('idiom'))();
  TextColumn get region => text().withDefault(const Constant('BOTH'))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (popularity_score BETWEEN 1 AND 100)',
    "CHECK (type IN ('idiom', 'slang', 'expression', 'proverb', 'saying'))",
    "CHECK (region IN ('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH'))",
  ];
}

/// Alternative English surface phrasings for a content entry with optional region.
@DataClassName('ContentVariant')
class ContentVariants extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contentId => integer().references(
    ContentEntries,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  TextColumn get variantText => text()();
  TextColumn get region => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {contentId, variantText},
  ];

  @override
  List<String> get customConstraints => [
    "CHECK (region IS NULL OR region IN ('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH'))",
  ];
}

/// Localized content text and optional usage notes.
@DataClassName('ContentTranslation')
class ContentTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contentId => integer().references(
    ContentEntries,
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
    {contentId, languageCode},
  ];
}

/// Ordered definitions belonging to a content entry.
class Definitions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contentId => integer().references(
    ContentEntries,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  IntColumn get displayOrder => integer().withDefault(const Constant(1))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {contentId, displayOrder},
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

/// Ordered usage examples belonging to a content entry (and optionally a definition).
class Examples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contentId => integer().references(
    ContentEntries,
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
    {contentId, displayOrder},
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

/// Many-to-many join table linking content entries and categories.
@DataClassName('ContentCategory')
@TableIndex(
  name: 'idx_content_categories_category_content',
  columns: {#categoryId, #contentId},
)
class ContentCategories extends Table {
  IntColumn get contentId => integer().references(
    ContentEntries,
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
  Set<Column<Object>> get primaryKey => {contentId, categoryId};
}

/// User-saved favourite content entries persisted inside the local SQLite database.
@DataClassName('FavoriteContent')
class FavoriteContents extends Table {
  IntColumn get contentId => integer().references(
    ContentEntries,
    #id,
    onDelete: KeyAction.cascade,
    onUpdate: KeyAction.cascade,
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {contentId};
}
