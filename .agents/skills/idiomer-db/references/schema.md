# Verified SQLite Schema Reference

Database: `idiomer.db` (inspected at `C:\Users\luai\Downloads\idiomer\idiomer.db`)

## Inspection snapshot

| Property | Verified value |
|---|---:|
| File size | 26,398,720 bytes |
| Encoding | UTF-8 |
| Page size | 4096 bytes |
| Journal mode | `delete` |
| Auto-vacuum | `0` |
| `user_version` | `0` |
| `schema_version` | `21` |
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
| `content_categories` | 39,030 |
| `content_translations` | 47,926 |
| `content_variants` | 2,849 |
| `contents` | 23,963 |
| `definition_translations` | 48,378 |
| `definitions` | 24,189 |
| `example_translations` | 81,446 |
| `examples` | 40,723 |
| `languages` | 2 |

## Relational model

`contents` is the root entity and stores an optional `popularity_score` (`1`–`100`), a required `type` (`'idiom'`, `'slang'`, `'expression'`, `'proverb'`, `'saying'`), and a required `region` (`'US'`, `'UK'`, `'AU'`, `'US_UK'`, `'US_AU'`, `'UK_AU'`, `'BOTH'`). Localized content text is stored in `content_translations`, and alternative surface phrasings (with an optional `region`) are stored in `content_variants`. Each content entry may have multiple `definitions` and `examples`; each definition and example has its own translation table. Contents and categories form a many-to-many relationship through `content_categories`. `languages` is referenced by all translation tables (not by `content_variants`).

```text
languages (code PK)
  ├── content_translations.language_code
  ├── category_translations.language_code
  ├── definition_translations.language_code
  └── example_translations.language_code

contents (id PK, popularity_score, type, region)
  ├── content_translations (content_id FK)
  ├── content_variants (content_id FK, region)
  ├── definitions (content_id FK)
  │     └── definition_translations (definition_id FK)
  ├── examples (content_id FK, definition_id nullable FK)
  │     └── example_translations (example_id FK)
  └── content_categories (content_id FK, category_id FK)

categories (id PK)
  ├── category_translations (category_id FK)
  └── content_categories (category_id FK)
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

### `content_categories`

```sql
CREATE TABLE content_categories (
    content_id  INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    PRIMARY KEY (content_id, category_id),
    CONSTRAINT fk_content_categories_content
        FOREIGN KEY (content_id) REFERENCES contents (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_content_categories_category
        FOREIGN KEY (category_id) REFERENCES categories (id)
        ON DELETE CASCADE ON UPDATE CASCADE
)
```

### `content_translations`

```sql
CREATE TABLE content_translations (
    id            INTEGER PRIMARY KEY,
    content_id    INTEGER NOT NULL,
    language_code TEXT    NOT NULL,
    text          TEXT    NOT NULL CHECK (length(trim(text)) > 0),
    notes         TEXT,
    CONSTRAINT fk_content_translations_content
        FOREIGN KEY (content_id) REFERENCES contents (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_content_translations_language
        FOREIGN KEY (language_code) REFERENCES languages (code)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_content_translations_content_lang
        UNIQUE (content_id, language_code)
)
```

### `content_variants`

```sql
CREATE TABLE content_variants (
    id           INTEGER PRIMARY KEY,
    content_id   INTEGER NOT NULL,
    variant_text TEXT    NOT NULL CHECK (length(trim(variant_text)) > 0),
    region       TEXT CHECK (region IS NULL OR region IN ('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH')),
    CONSTRAINT fk_content_variants_content
        FOREIGN KEY (content_id) REFERENCES contents (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_content_variants_content_text
        UNIQUE (content_id, variant_text)
)
```

### `contents`

```sql
CREATE TABLE contents (
    id               INTEGER PRIMARY KEY,
    popularity_score INTEGER CHECK (popularity_score BETWEEN 1 AND 100),
    type             TEXT NOT NULL DEFAULT 'idiom'
        CHECK (type IN ('idiom', 'slang', 'expression', 'proverb', 'saying')),
    region           TEXT NOT NULL DEFAULT 'BOTH'
        CHECK (region IN ('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH'))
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
    content_id    INTEGER NOT NULL,
    display_order INTEGER NOT NULL DEFAULT 1 CHECK (display_order >= 1),
    CONSTRAINT fk_definitions_content
        FOREIGN KEY (content_id) REFERENCES contents (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_definitions_content_order
        UNIQUE (content_id, display_order)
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
    content_id    INTEGER NOT NULL,
    definition_id INTEGER,
    display_order INTEGER NOT NULL DEFAULT 1 CHECK (display_order >= 1),
    CONSTRAINT fk_examples_content
        FOREIGN KEY (content_id) REFERENCES contents (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_examples_definition
        FOREIGN KEY (definition_id) REFERENCES definitions (id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT uq_examples_content_order
        UNIQUE (content_id, display_order)
)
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

The database also contains SQLite autoindexes created by primary-key and unique constraints. The following are the six explicitly declared indexes:

```sql
CREATE INDEX idx_category_translations_lang
    ON category_translations (language_code, category_id);
CREATE INDEX idx_content_categories_category_content
    ON content_categories (category_id, content_id);
CREATE INDEX idx_content_variants_text_nocase
    ON content_variants (variant_text COLLATE NOCASE);
CREATE INDEX idx_contents_popularity_score
    ON contents (popularity_score);
CREATE INDEX idx_contents_type_region
    ON contents (type, region, popularity_score);
CREATE INDEX idx_examples_definition_id
    ON examples (definition_id)
    WHERE definition_id IS NOT NULL;
```

## Triggers

Both triggers reject an example whose non-null `definition_id` does not exist or belongs to a different content entry. One runs before insert; the other runs before updates to `content_id` or `definition_id`.

```sql
CREATE TRIGGER trg_examples_validate_definition_insert
BEFORE INSERT ON examples
WHEN NEW.definition_id IS NOT NULL
BEGIN
    SELECT CASE
        WHEN (SELECT content_id FROM definitions WHERE id = NEW.definition_id) IS NULL
            THEN RAISE(ABORT, 'Invalid definition_id: definition does not exist')
        WHEN (SELECT content_id FROM definitions WHERE id = NEW.definition_id) != NEW.content_id
            THEN RAISE(ABORT, 'Cross-content reference violation: definition_id belongs to a different content entry')
    END;
END
```

```sql
CREATE TRIGGER trg_examples_validate_definition_update
BEFORE UPDATE OF content_id, definition_id ON examples
WHEN NEW.definition_id IS NOT NULL
BEGIN
    SELECT CASE
        WHEN (SELECT content_id FROM definitions WHERE id = NEW.definition_id) IS NULL
            THEN RAISE(ABORT, 'Invalid definition_id: definition does not exist')
        WHEN (SELECT content_id FROM definitions WHERE id = NEW.definition_id) != NEW.content_id
            THEN RAISE(ABORT, 'Cross-content reference violation: definition_id belongs to a different content entry')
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
- `contents`: 23,963 rows; IDs range from 1 to 27,299 and are not contiguous. `popularity_score` is populated for all 23,963 rows (range 1–100, average 54.94 across all 100 distinct values). `type` distribution: `idiom` (17,128), `slang` (2,385), `expression` (2,028), `proverb` (1,649), `saying` (773). `region` distribution: `BOTH` (20,516), `US` (1,756), `UK` (1,583), `AU` (91), `US_UK` (8), `UK_AU` (8), `US_AU` (1).
- `content_translations`: 47,926 rows (23,963 English and 23,963 Arabic — 100% coverage); `notes` is nullable (9,713 English and 9,713 Arabic non-null rows).
- `content_variants`: 2,849 rows covering 2,720 distinct content entries (IDs range from 1 to 2,943, not contiguous); stores English alternative phrasings with no `language_code` column. `region` is nullable (81 `NULL` rows) and populated on 2,768 rows (`BOTH`: 2,591, `UK`: 129, `US`: 48).
- `definitions`: 24,189 rows covering all 23,963 content entries (IDs range from 86 to 32,829, not contiguous); `display_order` ranges from 1 to 2.
- `definition_translations`: 48,378 rows (24,189 English and 24,189 Arabic — 100% coverage). Inline `**...**` markers appear in 53 English meanings and 0 Arabic meanings.
- `examples`: 40,723 rows covering all 23,963 content entries (IDs range from 88 to 48,888, not contiguous; 1–4 examples per content entry and 1–2 per definition); `definition_id` is nullable (0 null rows in current snapshot); `display_order` ranges from 1 to 4.
- `example_translations`: 81,446 rows (40,723 English and 40,723 Arabic — 100% coverage). Inline `**...**` markers appear in 37,465 English sentences and 10,369 Arabic sentences.
- `content_categories`: 39,030 links covering all 23,963 content entries and all 25 categories.
- `categories`: 25 rows (`id` 1–25, contiguous); `category_translations`: 50 rows (25 English and 25 Arabic), all with non-null `description`.
- Translation tables enforce one row per parent entity and language.
- `content_variants` enforces uniqueness per `(content_id, variant_text)`.
- `category_translations` enforces unique `(language_code, name)`. `content_translations.text`, `definition_translations.meaning`, and `example_translations.sentence` do not have language-wide unique indexes across different parents (0 duplicate English texts, 549 duplicate Arabic text rows across 379 distinct values, 69 duplicate English meaning rows across 47 distinct values, 21 duplicate Arabic meaning rows across 17 distinct values, 0 duplicate English sentences, and 4 duplicate Arabic sentence rows exist in the current snapshot).
- No FTS virtual table, views, `slug` column, normalized text columns, or normalized indexes exist.

## SQLite system tables

- `sqlite_sequence` and `sqlite_stat1` are not present in the current database (primary keys do not use `AUTOINCREMENT`, and `ANALYZE` statistics are not stored).

## Important constraints and delete behavior

- `contents.popularity_score` is constrained by `CHECK (popularity_score BETWEEN 1 AND 100)`.
- `contents.type` is constrained by `CHECK (type IN ('idiom', 'slang', 'expression', 'proverb', 'saying'))` (default `'idiom'`).
- `contents.region` is constrained by `CHECK (region IN ('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH'))` (default `'BOTH'`).
- `content_variants.region` is constrained by `CHECK (region IS NULL OR region IN ('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH'))`.
- Deleting a content entry cascades to its translations, variants, definitions, examples, and category links.
- Deleting a definition sets a referencing example's `definition_id` to `NULL`.
- Deleting a category cascades to category translations and content-category links.
- Deleting a referenced language is restricted (covers translation tables; `content_variants` does not reference `languages`).
- Foreign keys use `ON UPDATE CASCADE`.
- The example triggers enforce that `examples.definition_id`, when present, belongs to the same `content_id` as the example.

Snapshot values above describe the supplied database at inspection time. Re-check the live file before relying on them after migrations or data updates.
