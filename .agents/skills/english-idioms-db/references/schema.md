# Verified SQLite Schema Reference

Database: `english_idioms.db` (inspected at `C:\Users\luai\Downloads\idiomer\english_idioms.db`)

## Inspection snapshot

| Property | Verified value |
|---|---:|
| File size | 24,018,944 bytes |
| Encoding | UTF-8 |
| Page size | 4096 bytes |
| Journal mode | `delete` |
| Auto-vacuum | `0` |
| `user_version` | `0` |
| `schema_version` | `80` |
| `application_id` | `0` |
| Views | 0 |
| `PRAGMA integrity_check` | `ok` |
| `PRAGMA foreign_key_check` | no violations |

Foreign-key declarations exist, but enforcement must be enabled on each connection with `PRAGMA foreign_keys = ON;`.

## Table row counts

| Table | Rows |
|---|---:|
| `android_metadata` | 1 |
| `categories` | 25 |
| `category_translations` | 50 |
| `definition_translations` | 24,990 |
| `definitions` | 14,719 |
| `example_translations` | 42,860 |
| `examples` | 22,458 |
| `idiom_categories` | 28,052 |
| `idiom_translations` | 24,476 |
| `idiom_variants` | 2,085 |
| `idioms` | 14,439 |
| `languages` | 2 |

## Relational model

`idioms` is the root entity and stores an optional `popularity_score` (`1`–`100`). Localized idiom text is stored in `idiom_translations`, and alternative surface phrasings per language are stored in `idiom_variants`. Each idiom may have multiple `definitions` and `examples`; each definition and example has its own translation table. Idioms and categories form a many-to-many relationship through `idiom_categories`. `languages` is referenced by all translation tables and by `idiom_variants`.

```text
languages (code PK)
  ├── idiom_translations.language_code
  ├── idiom_variants.language_code
  ├── category_translations.language_code
  ├── definition_translations.language_code
  └── example_translations.language_code

idioms (id PK, slug, popularity_score)
  ├── idiom_translations (idiom_id FK)
  ├── idiom_variants (idiom_id FK)
  ├── definitions (idiom_id FK)
  │     └── definition_translations (definition_id FK)
  ├── examples (idiom_id FK, definition_id nullable FK)
  │     └── example_translations (example_id FK)
  └── idiom_categories (idiom_id FK, category_id FK)

categories (id PK)
  ├── category_translations (category_id FK)
  └── idiom_categories (category_id FK)
```

## Exact table DDL

### `android_metadata`

```sql
CREATE TABLE android_metadata (locale TEXT)
```

### `categories`

```sql
CREATE TABLE categories (
    id            TEXT    PRIMARY KEY CHECK (
                              length(trim(id)) > 0
                              AND id = lower(id)
                              AND id NOT GLOB '*[^a-z0-9_]*'
                              AND id NOT GLOB '[0-9]*'
                          ),
    display_order INTEGER NOT NULL UNIQUE CHECK (display_order >= 1)
)
```

### `category_translations`

```sql
CREATE TABLE category_translations (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id   TEXT    NOT NULL,
    language_code TEXT    NOT NULL,
    name          TEXT    NOT NULL CHECK (length(trim(name)) > 0),
    description   TEXT,
    CONSTRAINT fk_category_translations_category
        FOREIGN KEY (category_id) REFERENCES categories (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_category_translations_language
        FOREIGN KEY (language_code) REFERENCES languages (code)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_category_translations_cat_lang
        UNIQUE (category_id, language_code),
    CONSTRAINT uq_category_translations_lang_name
        UNIQUE (language_code, name)
)
```

### `definition_translations`

```sql
CREATE TABLE "definition_translations" (
    id                 INTEGER PRIMARY KEY AUTOINCREMENT,
    definition_id      INTEGER NOT NULL,
    language_code      TEXT    NOT NULL,
    meaning            TEXT    NOT NULL CHECK (length(trim(meaning)) > 0),
    CONSTRAINT fk_definition_translations_definition
        FOREIGN KEY (definition_id) REFERENCES definitions (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_definition_translations_language
        FOREIGN KEY (language_code) REFERENCES languages (code)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_definition_translations_def_lang
        UNIQUE (definition_id, language_code)
)
```

### `definitions`

```sql
CREATE TABLE "definitions" (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    idiom_id      INTEGER NOT NULL,
    display_order INTEGER NOT NULL DEFAULT 1 CHECK (display_order >= 1),
    CONSTRAINT fk_definitions_idiom
        FOREIGN KEY (idiom_id) REFERENCES idioms (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_definitions_idiom_order
        UNIQUE (idiom_id, display_order)
)
```

### `example_translations`

```sql
CREATE TABLE "example_translations" (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    example_id          INTEGER NOT NULL,
    language_code       TEXT    NOT NULL,
    sentence            TEXT    NOT NULL CHECK (length(trim(sentence)) > 0),
    CONSTRAINT fk_example_translations_example
        FOREIGN KEY (example_id) REFERENCES examples (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_example_translations_language
        FOREIGN KEY (language_code) REFERENCES languages (code)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_example_translations_example_lang
        UNIQUE (example_id, language_code)
)
```

### `examples`

```sql
CREATE TABLE "examples" (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    idiom_id      INTEGER NOT NULL,
    definition_id INTEGER,
    display_order INTEGER NOT NULL DEFAULT 1 CHECK (display_order >= 1),
    CONSTRAINT fk_examples_idiom
        FOREIGN KEY (idiom_id) REFERENCES idioms (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_examples_definition
        FOREIGN KEY (definition_id) REFERENCES definitions (id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT uq_examples_idiom_order
        UNIQUE (idiom_id, display_order)
)
```

### `idiom_categories`

```sql
CREATE TABLE idiom_categories (
    idiom_id    INTEGER NOT NULL,
    category_id TEXT    NOT NULL,
    PRIMARY KEY (idiom_id, category_id),
    CONSTRAINT fk_idiom_categories_idiom
        FOREIGN KEY (idiom_id) REFERENCES idioms (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_idiom_categories_category
        FOREIGN KEY (category_id) REFERENCES categories (id)
        ON DELETE CASCADE ON UPDATE CASCADE
)
```

### `idiom_translations`

```sql
CREATE TABLE "idiom_translations" (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    idiom_id        INTEGER NOT NULL,
    language_code   TEXT    NOT NULL,
    text            TEXT    NOT NULL CHECK (length(trim(text)) > 0),
    notes           TEXT,
    CONSTRAINT fk_idiom_translations_idiom
        FOREIGN KEY (idiom_id) REFERENCES idioms (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_idiom_translations_language
        FOREIGN KEY (language_code) REFERENCES languages (code)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_idiom_translations_idiom_lang
        UNIQUE (idiom_id, language_code)
)
```

### `idiom_variants`

```sql
CREATE TABLE idiom_variants (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        idiom_id      INTEGER NOT NULL,
        language_code TEXT    NOT NULL DEFAULT 'en',
        variant_text  TEXT    NOT NULL CHECK (length(trim(variant_text)) > 0),
        CONSTRAINT fk_idiom_variants_idiom
            FOREIGN KEY (idiom_id) REFERENCES idioms (id)
            ON DELETE CASCADE ON UPDATE CASCADE,
        CONSTRAINT fk_idiom_variants_language
            FOREIGN KEY (language_code) REFERENCES languages (code)
            ON DELETE RESTRICT ON UPDATE CASCADE,
        CONSTRAINT uq_idiom_variants_idiom_lang_text
            UNIQUE (idiom_id, language_code, variant_text)
    )
```

### `idioms`

```sql
CREATE TABLE idioms (
    id   INTEGER PRIMARY KEY,
    slug TEXT UNIQUE CHECK (slug IS NULL OR (length(trim(slug)) > 0 AND slug = lower(slug)))
, popularity_score INTEGER CHECK (popularity_score BETWEEN 1 AND 100))
```

### `languages`

```sql
CREATE TABLE languages (
    code      TEXT PRIMARY KEY CHECK (length(trim(code)) >= 2 AND code = lower(code)),
    name      TEXT NOT NULL UNIQUE CHECK (length(trim(name)) > 0),
    direction TEXT NOT NULL CHECK (direction IN ('ltr', 'rtl'))
)
```

## Explicit indexes

The database also contains SQLite autoindexes created by primary-key and unique constraints. The following are the eleven explicitly declared indexes:

```sql
CREATE INDEX idx_category_translations_lang
    ON category_translations (language_code, category_id);
CREATE INDEX idx_definition_translations_lang_def
    ON definition_translations (language_code, definition_id);
CREATE INDEX idx_example_translations_lang_ex
    ON example_translations (language_code, example_id);
CREATE INDEX idx_examples_definition_id
    ON examples (definition_id)
    WHERE definition_id IS NOT NULL;
CREATE INDEX idx_idiom_categories_category_idiom
    ON idiom_categories (category_id, idiom_id);
CREATE INDEX idx_idiom_variants_idiom_id ON idiom_variants (idiom_id);
CREATE INDEX idx_idiom_variants_lang_text_nocase ON idiom_variants (language_code, variant_text COLLATE NOCASE);
CREATE INDEX idx_idioms_popularity_score ON idioms (popularity_score);
CREATE UNIQUE INDEX uq_definition_translations_lang_meaning
    ON definition_translations (language_code, meaning);
CREATE UNIQUE INDEX uq_example_translations_lang_sentence
    ON example_translations (language_code, sentence);
CREATE UNIQUE INDEX uq_idiom_translations_lang_text
    ON idiom_translations (language_code, text);
```

## Triggers

Both triggers reject an example whose non-null `definition_id` does not exist or belongs to a different idiom. One runs before insert; the other runs before updates to `idiom_id` or `definition_id`.

```sql
CREATE TRIGGER trg_examples_validate_definition_insert
BEFORE INSERT ON examples
WHEN NEW.definition_id IS NOT NULL
BEGIN
    SELECT CASE
        WHEN (SELECT idiom_id FROM definitions WHERE id = NEW.definition_id) IS NULL
            THEN RAISE(ABORT, 'Invalid definition_id: definition does not exist')
        WHEN (SELECT idiom_id FROM definitions WHERE id = NEW.definition_id) != NEW.idiom_id
            THEN RAISE(ABORT, 'Cross-idiom reference violation: definition_id belongs to a different idiom')
    END;
END
CREATE TRIGGER trg_examples_validate_definition_update
BEFORE UPDATE OF idiom_id, definition_id ON examples
WHEN NEW.definition_id IS NOT NULL
BEGIN
    SELECT CASE
        WHEN (SELECT idiom_id FROM definitions WHERE id = NEW.definition_id) IS NULL
            THEN RAISE(ABORT, 'Invalid definition_id: definition does not exist')
        WHEN (SELECT idiom_id FROM definitions WHERE id = NEW.definition_id) != NEW.idiom_id
            THEN RAISE(ABORT, 'Cross-idiom reference violation: definition_id belongs to a different idiom')
    END;
END
```

## Supported languages

| Code | Name | Direction |
|---|---|---|
| `ar` | Arabic | `rtl` |
| `en` | English | `ltr` |

## Category lookup data

Category IDs are lowercase `snake_case` identifiers. `display_order` is unique and determines presentation order. Names and descriptions are localized in `category_translations`.

| Order | ID | English name | Arabic name |
|---:|---|---|---|
| 1 | `daily_life` | Daily Life | الحياة اليومية |
| 2 | `business` | Business | الأعمال والتجارة |
| 3 | `education` | Education | التعليم والتعلم |
| 4 | `relationships` | Relationships | العلاقات الاجتماعية |
| 5 | `emotions` | Emotions | المشاعر والانفعالات |
| 6 | `communication` | Communication | التواصل والحوار |
| 7 | `success` | Success | النجاح والإنجاز |
| 8 | `failure` | Failure | الإخفاق والتعثر |
| 9 | `money` | Money | المال والاقتصاد |
| 10 | `work` | Work | العمل والمهنة |
| 11 | `health` | Health | الصحة والعافية |
| 12 | `food` | Food | الطعام والمائدة |
| 13 | `travel` | Travel | السفر والتنقل |
| 14 | `time` | Time | الوقت والزمن |
| 15 | `weather` | Weather | الطقس والمناخ |
| 16 | `animals` | Animals | الحيوانات والطيور |
| 17 | `nature` | Nature | الطبيعة والبيئة |
| 18 | `technology` | Technology | التقنية والآلات |
| 19 | `decision_making` | Decision Making | اتخاذ القرار |
| 20 | `personality` | Personality | الشخصية والطباع |
| 21 | `law_crime` | Law & Crime | القانون والجريمة |
| 22 | `politics` | Politics & Society | السياسة والمجتمع |
| 23 | `sports` | Sports & Games | الرياضة والألعاب |
| 24 | `love` | Love & Romance | الحب والرومانسية |
| 25 | `luck_fate` | Luck & Fate | الحظ والقدر |

## Verified structural notes

- `idioms`: 14,439 rows; IDs range from 1 to 14,594 and are not contiguous. No current row has a null `slug`. `popularity_score` is populated for all 14,439 rows (range 1–100, average 55.91 across 83 distinct values).
- `idiom_translations`: 24,476 rows (14,439 English and 10,037 Arabic); `notes` is nullable.
- `idiom_variants`: 2,085 rows, all currently `en`, covering 1,991 distinct idioms.
- `definitions`: 14,719 rows; `display_order` ranges from 1 to 2.
- `definition_translations`: 24,990 rows (14,719 English and 10,271 Arabic).
- `examples`: 22,458 rows; `definition_id` is nullable (0 null rows in current snapshot); `display_order` ranges from 1 to 4.
- `example_translations`: 42,860 rows (22,458 English and 20,402 Arabic).
- `idiom_categories`: 28,052 links.
- `categories`: 25 rows; `category_translations`: 50 rows (25 English and 25 Arabic).
- Translation tables enforce one row per parent entity and language.
- `idiom_variants` enforces uniqueness per `(idiom_id, language_code, variant_text)`.
- Unique indexes also prevent duplicate idiom text, definition meaning, and example sentence within the same language.
- No FTS virtual table, views, normalized text columns, or normalized indexes exist.

## SQLite system tables

- `sqlite_sequence` tracks AUTOINCREMENT sequences for `category_translations`, `definition_translations`, `definitions`, `example_translations`, `examples`, `idiom_translations`, and `idiom_variants`.
- `sqlite_stat1` is populated by `ANALYZE`.

## Important constraints and delete behavior

- `idioms.popularity_score` is constrained by `CHECK (popularity_score BETWEEN 1 AND 100)`.
- Deleting an idiom cascades to its translations, variants, definitions, examples, and category links.
- Deleting a definition sets a referencing example's `definition_id` to `NULL`.
- Deleting a category cascades to category translations and idiom-category links.
- Deleting a referenced language is restricted (covers translation tables and `idiom_variants`).
- Foreign keys use `ON UPDATE CASCADE`.
- The example triggers enforce that `examples.definition_id`, when present, belongs to the same `idiom_id` as the example.

Snapshot values above describe the supplied database at inspection time. Re-check the live file before relying on them after migrations or data updates.
