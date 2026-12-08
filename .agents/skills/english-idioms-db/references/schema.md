# Verified SQLite Schema Reference

Database: `english_idioms.db` (inspected at `C:\Users\luai\Downloads\idiomer\english_idioms.db`)

## Inspection snapshot

| Property | Verified value |
|---|---:|
| File size | 30,101,504 bytes |
| Encoding | UTF-8 |
| Page size | 4096 bytes |
| Journal mode | `delete` |
| Auto-vacuum | `0` |
| `user_version` | `0` |
| `schema_version` | `41` |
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
| `definition_translations` | 50,452 |
| `definitions` | 25,226 |
| `example_translations` | 84,208 |
| `examples` | 42,104 |
| `idiom_categories` | 40,349 |
| `idiom_translations` | 50,000 |
| `idiom_variants` | 2,784 |
| `idioms` | 25,000 |
| `languages` | 2 |

## Relational model

`idioms` is the root entity and stores an optional `popularity_score` (`1`–`100`), a required `type` (`'idiom'`, `'slang'`, `'expression'`, `'proverb'`), and a required `region` (`'us'`, `'uk'`, `'both'`). Localized idiom text is stored in `idiom_translations`, and alternative surface phrasings (with an optional `region`) are stored in `idiom_variants`. Each idiom may have multiple `definitions` and `examples`; each definition and example has its own translation table. Idioms and categories form a many-to-many relationship through `idiom_categories`. `languages` is referenced by all translation tables (not by `idiom_variants`).

```text
languages (code PK)
  ├── idiom_translations.language_code
  ├── category_translations.language_code
  ├── definition_translations.language_code
  └── example_translations.language_code

idioms (id PK, popularity_score, type, region)
  ├── idiom_translations (idiom_id FK)
  ├── idiom_variants (idiom_id FK, region)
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
CREATE TABLE android_metadata (
    locale TEXT
)
```

### `categories`

```sql
CREATE TABLE categories (
    id            INTEGER PRIMARY KEY CHECK (id >= 1),
    display_order INTEGER NOT NULL UNIQUE CHECK (display_order >= 1)
)
```

### `category_translations`

```sql
CREATE TABLE category_translations (
    id            INTEGER PRIMARY KEY,
    category_id   INTEGER NOT NULL,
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
CREATE TABLE definition_translations (
    id            INTEGER PRIMARY KEY,
    definition_id INTEGER NOT NULL,
    language_code TEXT    NOT NULL,
    meaning       TEXT    NOT NULL CHECK (length(trim(meaning)) > 0),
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
CREATE TABLE definitions (
    id            INTEGER PRIMARY KEY,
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
CREATE TABLE example_translations (
    id            INTEGER PRIMARY KEY,
    example_id    INTEGER NOT NULL,
    language_code TEXT    NOT NULL,
    sentence      TEXT    NOT NULL CHECK (length(trim(sentence)) > 0),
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
CREATE TABLE examples (
    id            INTEGER PRIMARY KEY,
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
    category_id INTEGER NOT NULL,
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
CREATE TABLE idiom_translations (
    id            INTEGER PRIMARY KEY,
    idiom_id      INTEGER NOT NULL,
    language_code TEXT    NOT NULL,
    text          TEXT    NOT NULL CHECK (length(trim(text)) > 0),
    notes         TEXT,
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
    id           INTEGER PRIMARY KEY,
    idiom_id     INTEGER NOT NULL,
    variant_text TEXT    NOT NULL CHECK (length(trim(variant_text)) > 0), region TEXT CHECK (region IS NULL OR region IN ('us', 'uk', 'both')),
    CONSTRAINT fk_idiom_variants_idiom
        FOREIGN KEY (idiom_id) REFERENCES idioms (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_idiom_variants_idiom_text
        UNIQUE (idiom_id, variant_text)
)
```

### `idioms`

```sql
CREATE TABLE idioms (
    id               INTEGER PRIMARY KEY,
    popularity_score INTEGER CHECK (popularity_score BETWEEN 1 AND 100)
, type TEXT NOT NULL DEFAULT 'idiom' CHECK (type IN ('idiom', 'slang', 'expression', 'proverb')), region TEXT NOT NULL DEFAULT 'both' CHECK (region IN ('us', 'uk', 'both')))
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

The database also contains SQLite autoindexes created by primary-key and unique constraints. The following are the seven explicitly declared indexes:

```sql
CREATE INDEX idx_category_translations_lang
    ON category_translations (language_code, category_id);
CREATE INDEX idx_examples_definition_id
    ON examples (definition_id)
    WHERE definition_id IS NOT NULL;
CREATE INDEX idx_idiom_categories_category_idiom
    ON idiom_categories (category_id, idiom_id);
CREATE INDEX idx_idiom_variants_idiom_id
    ON idiom_variants (idiom_id);
CREATE INDEX idx_idiom_variants_text_nocase
    ON idiom_variants (variant_text COLLATE NOCASE);
CREATE INDEX idx_idioms_popularity_score
    ON idioms (popularity_score);
CREATE INDEX idx_idioms_type_region ON idioms (type, region, popularity_score);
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

Category IDs are positive integers (`1`–`25`, currently matching `display_order`). `display_order` is unique and determines presentation order. Names and descriptions are localized in `category_translations`.

| ID | Order | English name | Arabic name |
|---:|---:|---|---|
| 1 | 1 | Everyday | اليومية |
| 2 | 2 | Business | الأعمال |
| 3 | 3 | Education | التعليم |
| 4 | 4 | Relationships | العلاقات |
| 5 | 5 | Emotions | المشاعر |
| 6 | 6 | Communication | التواصل |
| 7 | 7 | Success | النجاح |
| 8 | 8 | Failure | الإخفاق |
| 9 | 9 | Money | المال |
| 10 | 10 | Work | العمل |
| 11 | 11 | Health | الصحة |
| 12 | 12 | Food | الطعام |
| 13 | 13 | Travel | السفر |
| 14 | 14 | Time | الوقت |
| 15 | 15 | Weather | الطقس |
| 16 | 16 | Animals | الحيوانات |
| 17 | 17 | Nature | الطبيعة |
| 18 | 18 | Technology | التقنية |
| 19 | 19 | Decisions | القرارات |
| 20 | 20 | Personality | الشخصية |
| 21 | 21 | Law | القانون |
| 22 | 22 | Politics | السياسة |
| 23 | 23 | Sports | الرياضة |
| 24 | 24 | Love | الحب |
| 25 | 25 | Luck | الحظ |

## Verified structural notes

- `android_metadata`: 1 row (`'en_US'`).
- `idioms`: 25,000 rows; IDs range from 1 to 26,596 and are not contiguous. `popularity_score` is populated for all 25,000 rows (range 1–100, average 54.59 across all 100 distinct values). `type` distribution: `idiom` (17,741), `expression` (2,928), `slang` (2,882), `proverb` (1,449). `region` distribution: `both` (21,325), `us` (2,006), `uk` (1,669).
- `idiom_translations`: 50,000 rows (25,000 English and 25,000 Arabic — 100% coverage); `notes` is nullable (14,086 English and 12,422 Arabic non-null rows).
- `idiom_variants`: 2,784 rows covering 2,661 distinct idioms (IDs range from 1 to 2,852, not contiguous); stores English alternative phrasings with no `language_code` column. `region` is nullable and currently populated on all 2,784 rows (`both`: 2,608, `uk`: 130, `us`: 46).
- `definitions`: 25,226 rows covering all 25,000 idioms (IDs range from 86 to 31,845, not contiguous); `display_order` ranges from 1 to 2 (226 idioms have 2 definitions).
- `definition_translations`: 50,452 rows (25,226 English and 25,226 Arabic — 100% coverage). Inline `**...**` markers appear in 53 English meanings and 0 Arabic meanings.
- `examples`: 42,104 rows covering all 25,000 idioms (IDs range from 88 to 47,904, not contiguous; 1–4 examples per idiom and 1–2 per definition); `definition_id` is nullable (0 null rows in current snapshot); `display_order` ranges from 1 to 4.
- `example_translations`: 84,208 rows (42,104 English and 42,104 Arabic — 100% coverage). Inline `**...**` markers appear in 39,687 English sentences and 10,708 Arabic sentences.
- `idiom_categories`: 40,349 links covering all 25,000 idioms and all 25 categories.
- `categories`: 25 rows (`id` 1–25, contiguous); `category_translations`: 50 rows (25 English and 25 Arabic), all with non-null `description`.
- Translation tables enforce one row per parent entity and language.
- `idiom_variants` enforces uniqueness per `(idiom_id, variant_text)`.
- `category_translations` enforces unique `(language_code, name)`. `idiom_translations.text`, `definition_translations.meaning`, and `example_translations.sentence` do not have language-wide unique indexes across different parents (0 duplicate idiom texts, 52 duplicate English meanings, 19 duplicate Arabic meanings, and 6 duplicate Arabic sentences exist in the current snapshot).
- No FTS virtual table, views, `slug` column, normalized text columns, or normalized indexes exist.

## SQLite system tables

- `sqlite_sequence` and `sqlite_stat1` are not present in the current database (primary keys do not use `AUTOINCREMENT`, and `ANALYZE` statistics are not stored).

## Important constraints and delete behavior

- `idioms.popularity_score` is constrained by `CHECK (popularity_score BETWEEN 1 AND 100)`.
- `idioms.type` is constrained by `CHECK (type IN ('idiom', 'slang', 'expression', 'proverb'))` (default `'idiom'`).
- `idioms.region` is constrained by `CHECK (region IN ('us', 'uk', 'both'))` (default `'both'`).
- `idiom_variants.region` is constrained by `CHECK (region IS NULL OR region IN ('us', 'uk', 'both'))`.
- Deleting an idiom cascades to its translations, variants, definitions, examples, and category links.
- Deleting a definition sets a referencing example's `definition_id` to `NULL`.
- Deleting a category cascades to category translations and idiom-category links.
- Deleting a referenced language is restricted (covers translation tables; `idiom_variants` does not reference `languages`).
- Foreign keys use `ON UPDATE CASCADE`.
- The example triggers enforce that `examples.definition_id`, when present, belongs to the same `idiom_id` as the example.

Snapshot values above describe the supplied database at inspection time. Re-check the live file before relying on them after migrations or data updates.
