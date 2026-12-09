/// Regional usage classification stored in `contents.region` and `content_variants.region`.
enum ContentRegion {
  both('both'),
  us('us'),
  uk('uk');

  final String dbValue;

  const ContentRegion(this.dbValue);

  static ContentRegion fromDb(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'us' => ContentRegion.us,
      'uk' => ContentRegion.uk,
      _ => ContentRegion.both,
    };
  }

  static ContentRegion? fromNullableDb(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return fromDb(value);
  }
}
