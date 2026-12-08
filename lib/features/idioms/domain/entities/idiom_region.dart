/// Regional usage classification stored in `idioms.region` and `idiom_variants.region`.
enum IdiomRegion {
  both('both'),
  us('us'),
  uk('uk');

  final String dbValue;

  const IdiomRegion(this.dbValue);

  static IdiomRegion fromDb(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'us' => IdiomRegion.us,
      'uk' => IdiomRegion.uk,
      _ => IdiomRegion.both,
    };
  }

  static IdiomRegion? fromNullableDb(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return fromDb(value);
  }
}
