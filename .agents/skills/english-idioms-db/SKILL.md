---
name: english-idioms-db
description: Use when an agent needs to inspect, query, extend, validate, or maintain the `english_idioms.db` SQLite database used by the English–Arabic idioms application. Recommended for coding agents working on database access, repository queries, localization, migrations, imports, exports, or data-integrity tasks involving this database.
---

# English Idioms Database

Use this skill whenever a task depends on the structure or contents of `english_idioms.db` (formerly `english_idioms_i18n.db`). Treat the database itself and the bundled schema reference as the source of truth; do not infer schema details from application models or older documentation.

## Workflow

1. **Locate the database.** Find the actual `english_idioms.db` file in the project or supplied files. Do not create a replacement database if the file is missing; report that it could not be found.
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

The database stores idioms independently from their localized text. Each idiom carries an optional `popularity_score` (`1`–`100`, indexed via `idx_idioms_popularity_score`), a `type` (`'idiom'`, `'slang'`, `'expression'`, `'proverb'`), and a `region` (`'us'`, `'uk'`, `'both'`), with `(type, region, popularity_score)` indexed via `idx_idioms_type_region`. Each idiom can have multiple definitions, examples, alternative English surface phrasings (`idiom_variants`, each with an optional `region`), and assigned integer categories (`1`–`25`).

- `idioms` → `idiom_translations`
- `idioms` → `idiom_variants`
- `idioms` → `definitions` → `definition_translations`
- `idioms` → `examples` → `example_translations`
- `idioms` ↔ `categories` through `idiom_categories`
- `categories` → `category_translations`
- `languages` is referenced by all four translation tables (`idiom_translations`, `category_translations`, `definition_translations`, `example_translations`). `idiom_variants` does not have a `language_code` column and does not reference `languages`.

Supported language rows currently are Arabic (`ar`, RTL) and English (`en`, LTR). Both English and Arabic currently have 100% translation coverage across all idioms (`25,000`), definitions (`25,226`), examples (`42,104`), and categories (`25`). `idiom_variants` stores English alternative phrasings (with optional `region`). Retrieve language-specific content by filtering on `language_code` (use `LEFT JOIN` if missing translations for a future language should still appear); never infer a translation by changing or translating another row at query time unless the task explicitly asks for generated translations.

## Query patterns

### Fetch an idiom in one language

```sql
SELECT i.id, i.popularity_score, i.type, i.region, t.text, t.notes
FROM idioms AS i
JOIN idiom_translations AS t ON t.idiom_id = i.id
WHERE t.language_code = :language_code
  AND i.id = :idiom_id;
```

### Fetch an idiom's variants

```sql
SELECT v.id, v.variant_text, v.region
FROM idiom_variants AS v
WHERE v.idiom_id = :idiom_id
ORDER BY v.id;
```

To filter by region (including cross-region variants):

```sql
SELECT v.id, v.variant_text, v.region
FROM idiom_variants AS v
WHERE v.idiom_id = :idiom_id
  AND (v.region = :region OR v.region = 'both' OR v.region IS NULL)
ORDER BY v.id;
```

### Search idioms by canonical text or variant text (ordered by popularity)

```sql
SELECT DISTINCT
    i.id,
    i.popularity_score,
    i.type,
    i.region,
    it.text
FROM idioms AS i
JOIN idiom_translations AS it
  ON it.idiom_id = i.id
 AND it.language_code = :language_code
LEFT JOIN idiom_variants AS iv
  ON iv.idiom_id = i.id
WHERE it.text LIKE :pattern COLLATE NOCASE
   OR iv.variant_text LIKE :pattern COLLATE NOCASE
ORDER BY i.popularity_score DESC, it.text COLLATE NOCASE;
```

`idx_idiom_variants_text_nocase` supports prefix `LIKE 'term%'` or exact case-insensitive lookups on `(variant_text COLLATE NOCASE)`; `idx_idioms_popularity_score` indexes `idioms(popularity_score)`; `idx_idioms_type_region` indexes `idioms(type, region, popularity_score)` when filtering by `type` and/or `region`. Note that `idiom_variants` stores English surface variants without a `language_code` column; omit or keep the `LEFT JOIN idiom_variants` depending on whether Arabic queries should also match English variants.

### Fetch idioms with localized definitions and examples

```sql
SELECT
    i.id AS idiom_id,
    i.type,
    i.region,
    it.text AS idiom_text,
    d.id AS definition_id,
    d.display_order AS definition_order,
    dt.meaning,
    e.id AS example_id,
    e.display_order AS example_order,
    et.sentence
FROM idioms AS i
JOIN idiom_translations AS it
  ON it.idiom_id = i.id
 AND it.language_code = :language_code
LEFT JOIN definitions AS d
  ON d.idiom_id = i.id
LEFT JOIN definition_translations AS dt
  ON dt.definition_id = d.id
 AND dt.language_code = :language_code
LEFT JOIN examples AS e
  ON e.idiom_id = i.id
 AND (e.definition_id = d.id OR e.definition_id IS NULL)
LEFT JOIN example_translations AS et
  ON et.example_id = e.id
 AND et.language_code = :language_code
WHERE i.id = :idiom_id
ORDER BY d.display_order, e.display_order;
```

This join can produce repeated definition data when a definition has multiple examples. For APIs or object mapping, consider separate queries for idioms, definitions, and examples to avoid accidental duplicate objects.

### List categories in a language

```sql
SELECT c.id, c.display_order, ct.name, ct.description
FROM categories AS c
JOIN category_translations AS ct
  ON ct.category_id = c.id
WHERE ct.language_code = :language_code
ORDER BY c.display_order;
```

### Find idioms assigned to a category

```sql
SELECT i.id, i.popularity_score, i.type, i.region, it.text
FROM idiom_categories AS ic
JOIN idioms AS i ON i.id = ic.idiom_id
JOIN idiom_translations AS it ON it.idiom_id = i.id
WHERE ic.category_id = :category_id
  AND it.language_code = :language_code
ORDER BY i.popularity_score DESC, it.text COLLATE NOCASE;
```

`:category_id` is an integer (`1`–`25`).

### Check translation, type/region, and variant coverage

```sql
SELECT
    'idioms' AS entity,
    language_code,
    COUNT(*) AS rows
FROM idiom_translations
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

To inspect `idioms` and `idiom_variants` by `type` and `region`:

```sql
SELECT type, region, COUNT(*) AS rows
FROM idioms
GROUP BY type, region
ORDER BY type, region;

SELECT COALESCE(region, 'null') AS region, COUNT(*) AS rows
FROM idiom_variants
GROUP BY region
ORDER BY rows DESC;
```

## Write and migration rules

- Do not change primary keys, foreign keys, unique constraints, checks, indexes, or triggers unless the task explicitly requests a schema change.
- Insert the parent record before its dependent translations, variants, and relations.
- Keep `idioms.popularity_score` as `NULL` or an integer in `1..100` (`CHECK (popularity_score BETWEEN 1 AND 100)`).
- Keep `idioms.type` in `('idiom', 'slang', 'expression', 'proverb')` (defaults to `'idiom'`) and `idioms.region` in `('us', 'uk', 'both')` (defaults to `'both'`).
- Keep `categories.id` as a positive integer (`CHECK (id >= 1)`).
- Keep one translation per `(entity_id, language_code)`; the database enforces this with unique constraints.
- Keep `idiom_variants` unique per `(idiom_id, variant_text)` (`uq_idiom_variants_idiom_text`), with non-empty trimmed `variant_text` and `region` as `NULL` or in `('us', 'uk', 'both')`.
- `category_translations` enforces unique `(language_code, name)`. `idiom_translations.text`, `definition_translations.meaning`, and `example_translations.sentence` do not enforce language-wide uniqueness across different parents at the schema level (avoid unintended duplicate idiom `text` in application/import workflows).
- `examples.definition_id` is nullable. When non-null, it must reference a definition belonging to the same idiom; both insert and update triggers enforce this.
- Deleting an idiom cascades to its translations, variants, definitions, examples, and category links. Deleting a definition sets linked examples' `definition_id` to `NULL`. Deleting a category cascades to its translations and idiom links. Language deletion is restricted while translation tables reference it.
- Do not use `INSERT OR REPLACE` for relational records: SQLite `REPLACE` may delete the conflicting row before inserting, activating foreign-key cascades. Prefer a deliberate `UPDATE` or `INSERT ... ON CONFLICT DO UPDATE` where appropriate.
- Do not assume that `id` values are contiguous or that `MAX(id)` equals the row count.
- Preserve Arabic text exactly, including diacritics and punctuation, unless editing it is part of the task.
- Example sentences (`example_translations.sentence`) and a subset of English definition meanings (`definition_translations.meaning`) use inline `**...**` markdown-style markers around the target idiom or highlighted phrase (for example: `We had to **bite the bullet** and cut our marketing budget this quarter.`). Preserve or apply `**...**` markup consistently when inserting or updating examples/definitions, strip markers (`HighlightedMarkupText.stripMarkers`) for plain-text copy/share, and account for `**` markers when running substring matching or length checks.
- Use parameterized SQL for all user-provided values. Never build SQL by interpolating untrusted text.

## Important limitations

- The database has no views and no full-text-search (FTS) virtual table.
- There are no `idioms.slug`, `idiom_variants.language_code`, normalized-text/meaning/sentence columns, or normalized indexes.
- Do not query nonexistent objects such as `idioms_fts`, `idioms.slug`, `idiom_variants.language_code`, `normalized_text`, `normalized_meaning`, or `normalized_sentence`.
- Use ordinary indexed SQL search unless the project explicitly adds a search implementation. For substring matching, `LIKE '%term%'` may require a scan; do not claim it uses a normal B-tree index.
- The schema reference records the inspected database state. If the live database differs, trust the live schema for current operations, identify the difference, and update the reference only when asked.
