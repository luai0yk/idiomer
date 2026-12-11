---
name: idiomer-db
description: Use when an agent needs to inspect, query, extend, validate, or maintain the `idiomer.db` SQLite database used by the English–Arabic learning content application. Recommended for coding agents working on database access, repository queries, localization, migrations, imports, exports, or data-integrity tasks involving this database.
---

# Idiomer Database

Use this skill whenever a task depends on the structure or contents of `idiomer.db` (formerly `english_idioms.db` / `english_idioms_i18n.db`). Treat the database itself and the bundled schema reference as the source of truth; do not infer schema details from application models or older documentation.

## Workflow

1. **Locate the database.** Find the actual `idiomer.db` file in the project or supplied files. Do not create a replacement database if the file is missing; report that it could not be found.
2. **Inspect before acting.** For an unfamiliar task, inspect `sqlite_master`, relevant table definitions, indexes, triggers, and `PRAGMA` metadata. Consult [the verified schema reference](references/schema.md).
3. **Use a safe connection.** Enable foreign-key enforcement on every connection:
   ```sql
   PRAGMA foreign_keys = ON;
   ```
   Verify it with `PRAGMA foreign_keys;`. SQLite does not enable foreign-key enforcement by default on every connection.
4. **Query relationally.** Join translation tables through their parent IDs and `language_code`. Do not assume record IDs match across tables, even if some sample IDs happen to match.
5. **Preserve invariants.** Follow the constraints, uniqueness rules, cascading behavior, and example-definition trigger rules documented in the schema reference. Do not bypass them.
6. **Validate writes.** Use a transaction for related changes. After a write, run:
   ```sql
   PRAGMA integrity_check;
   PRAGMA foreign_key_check;
   ```
   Confirm expected row counts and translation coverage before reporting success.
7. **Report precisely.** Distinguish verified database facts from assumptions. Include the relevant table/column names and explain any missing or ambiguous data.

## Data model

The database stores English–Arabic learning content (`idiom`, `slang`, `expression`, `proverb`, `saying`) independently from localized text. Each row in `contents` carries an optional `popularity_score` (`1`–`100`, indexed via `idx_contents_popularity_score`), a `type` (`'idiom'`, `'slang'`, `'expression'`, `'proverb'`, `'saying'`), and a `region` (`'US'`, `'UK'`, `'AU'`, `'US_UK'`, `'US_AU'`, `'UK_AU'`, `'BOTH'`), with `(type, region, popularity_score)` indexed via `idx_contents_type_region`. Each content entry can have multiple definitions, examples, alternative English surface phrasings (`content_variants`, each with an optional `region`), and assigned integer categories (`1`–`25`).

- `contents` → `content_translations`
- `contents` → `content_variants`
- `contents` → `definitions` → `definition_translations`
- `contents` → `examples` → `example_translations`
- `contents` ↔ `categories` through `content_categories`
- `categories` → `category_translations`
- `languages` is referenced by all four translation tables (`content_translations`, `category_translations`, `definition_translations`, `example_translations`). `content_variants` does not have a `language_code` column and does not reference `languages`.

Supported language rows currently are Arabic (`ar`, RTL) and English (`en`, LTR). Both English and Arabic currently have 100% translation coverage across all content entries (`23,963`), definitions (`24,189`), examples (`40,723`), and categories (`25`). `content_variants` stores English alternative phrasings (with optional `region`). Retrieve language-specific content by filtering on `language_code` (use `LEFT JOIN` if missing translations for a future language should still appear); never infer a translation by changing or translating another row at query time unless the task explicitly asks for generated translations.

## Query patterns

### Fetch a content entry in one language

```sql
SELECT c.id, c.popularity_score, c.type, c.region, t.text, t.notes
FROM contents AS c
JOIN content_translations AS t ON t.content_id = c.id
WHERE t.language_code = :language_code
  AND c.id = :content_id;
```

### Fetch a content entry's variants

```sql
SELECT v.id, v.variant_text, v.region
FROM content_variants AS v
WHERE v.content_id = :content_id
ORDER BY v.id;
```

To filter by region (including cross-region variants):

```sql
SELECT v.id, v.variant_text, v.region
FROM content_variants AS v
WHERE v.content_id = :content_id
  AND (v.region = :region OR v.region = 'BOTH' OR v.region IS NULL)
ORDER BY v.id;
```

### Search content by canonical text or variant text (ordered by popularity)

```sql
SELECT DISTINCT
    c.id,
    c.popularity_score,
    c.type,
    c.region,
    ct.text
FROM contents AS c
JOIN content_translations AS ct
  ON ct.content_id = c.id
 AND ct.language_code = :language_code
LEFT JOIN content_variants AS cv
  ON cv.content_id = c.id
WHERE ct.text LIKE :pattern COLLATE NOCASE
   OR cv.variant_text LIKE :pattern COLLATE NOCASE
ORDER BY c.popularity_score DESC, ct.text COLLATE NOCASE;
```

`idx_content_variants_text_nocase` supports prefix `LIKE 'term%'` or exact case-insensitive lookups on `(variant_text COLLATE NOCASE)`; `idx_contents_popularity_score` indexes `contents(popularity_score)`; `idx_contents_type_region` indexes `contents(type, region, popularity_score)` when filtering by `type` and/or `region`. Note that `content_variants` stores English surface variants without a `language_code` column; omit or keep the `LEFT JOIN content_variants` depending on whether Arabic queries should also match English variants.

### Fetch content with localized definitions and examples

```sql
SELECT
    c.id AS content_id,
    c.type,
    c.region,
    ct.text AS content_text,
    d.id AS definition_id,
    d.display_order AS definition_order,
    dt.meaning,
    e.id AS example_id,
    e.display_order AS example_order,
    et.sentence
FROM contents AS c
JOIN content_translations AS ct
  ON ct.content_id = c.id
 AND ct.language_code = :language_code
LEFT JOIN definitions AS d
  ON d.content_id = c.id
LEFT JOIN definition_translations AS dt
  ON dt.definition_id = d.id
 AND dt.language_code = :language_code
LEFT JOIN examples AS e
  ON e.content_id = c.id
 AND (e.definition_id = d.id OR e.definition_id IS NULL)
LEFT JOIN example_translations AS et
  ON et.example_id = e.id
 AND et.language_code = :language_code
WHERE c.id = :content_id
ORDER BY d.display_order, e.display_order;
```

This join can produce repeated definition data when a definition has multiple examples. For APIs or object mapping, consider separate queries for content entries, definitions, and examples to avoid accidental duplicate objects.

### List categories in a language

```sql
SELECT c.id, c.display_order, ct.name, ct.description
FROM categories AS c
JOIN category_translations AS ct
  ON ct.category_id = c.id
WHERE ct.language_code = :language_code
ORDER BY c.display_order;
```

### Find content assigned to a category

```sql
SELECT c.id, c.popularity_score, c.type, c.region, ct.text
FROM content_categories AS cc
JOIN contents AS c ON c.id = cc.content_id
JOIN content_translations AS ct ON ct.content_id = c.id
WHERE cc.category_id = :category_id
  AND ct.language_code = :language_code
ORDER BY c.popularity_score DESC, ct.text COLLATE NOCASE;
```

`:category_id` is an integer (`1`–`25`).

### Check translation, type/region, and variant coverage

```sql
SELECT
    'contents' AS entity,
    language_code,
    COUNT(*) AS rows
FROM content_translations
GROUP BY language_code
UNION ALL
SELECT 'definitions', language_code, COUNT(*)
FROM definition_translations
GROUP BY language_code
UNION ALL
SELECT 'examples', language_code, COUNT(*)
FROM example_translations
GROUP BY language_code
UNION ALL
SELECT 'categories', language_code, COUNT(*)
FROM category_translations
GROUP BY language_code;
```

To inspect `contents` and `content_variants` by `type` and `region`:

```sql
SELECT type, region, COUNT(*) AS rows
FROM contents
GROUP BY type, region
ORDER BY type, region;

SELECT COALESCE(region, 'null') AS region, COUNT(*) AS rows
FROM content_variants
GROUP BY region
ORDER BY rows DESC;
```

## Write and migration rules

- Do not change primary keys, foreign keys, unique constraints, checks, indexes, or triggers unless the task explicitly requests a schema change.
- Insert the parent record before its dependent translations, variants, and relations.
- Keep `contents.popularity_score` as `NULL` or an integer in `1..100` (`CHECK (popularity_score BETWEEN 1 AND 100)`).
- Keep `contents.type` in `('idiom', 'slang', 'expression', 'proverb', 'saying')` (defaults to `'idiom'`) and `contents.region` in `('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH')` (defaults to `'BOTH'`).
- Keep `categories.id` as a positive integer (`CHECK (id >= 1)`).
- Keep one translation per `(entity_id, language_code)`; the database enforces this with unique constraints.
- Keep `content_variants` unique per `(content_id, variant_text)` (`uq_content_variants_content_text`), with non-empty trimmed `variant_text` and `region` as `NULL` or in `('US', 'UK', 'AU', 'US_UK', 'US_AU', 'UK_AU', 'BOTH')`.
- `category_translations` enforces unique `(language_code, name)`. `content_translations.text`, `definition_translations.meaning`, and `example_translations.sentence` do not enforce language-wide uniqueness across different parents at the schema level (avoid unintended duplicate `text` in application/import workflows).
- `examples.definition_id` is nullable. When non-null, it must reference a definition belonging to the same content entry; both insert and update triggers enforce this.
- Deleting a content entry cascades to its translations, variants, definitions, examples, and category links. Deleting a definition sets linked examples' `definition_id` to `NULL`. Deleting a category cascades to its translations and content links. Language deletion is restricted while translation tables reference it.
- Do not use `INSERT OR REPLACE` for relational records: SQLite `REPLACE` may delete the conflicting row before inserting, activating foreign-key cascades. Prefer a deliberate `UPDATE` or `INSERT ... ON CONFLICT DO UPDATE` where appropriate.
- Do not assume that `id` values are contiguous or that `MAX(id)` equals the row count.
- Preserve Arabic text exactly, including diacritics and punctuation, unless editing it is part of the task.
- Example sentences (`example_translations.sentence`) and a subset of English definition meanings (`definition_translations.meaning`) use inline `**...**` markdown-style markers around the target phrase (for example: `We had to **bite the bullet** and cut our marketing budget this quarter.`). Preserve or apply `**...**` markup consistently when inserting or updating examples/definitions, strip markers (`HighlightedMarkupText.stripMarkers`) for plain-text copy/share, and account for `**` markers when running substring matching or length checks.
- Use parameterized SQL for all user-provided values. Never build SQL by interpolating untrusted text.

## Important limitations

- The database has no views and no full-text-search (FTS) virtual table.
- There are no `contents.slug`, `content_variants.language_code`, normalized-text/meaning/sentence columns, or normalized indexes.
- Do not query nonexistent objects such as `contents_fts`, `idioms_fts`, `contents.slug`, `content_variants.language_code`, `normalized_text`, `normalized_meaning`, or `normalized_sentence`.
- Use ordinary indexed SQL search unless the project explicitly adds a search implementation. For substring matching, `LIKE '%term%'` may require a scan; do not claim it uses a normal B-tree index.
- The schema reference records the inspected database state. If the live database differs, trust the live schema for current operations, identify the difference, and update the reference only when asked.
