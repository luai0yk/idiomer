/// Regional usage classification stored in `contents.region` and `content_variants.region`.
enum ContentRegion {
  both('BOTH'),
  us('US'),
  uk('UK'),
  au('AU'),
  usUk('US_UK'),
  usAu('US_AU'),
  ukAu('UK_AU');

  final String dbValue;

  const ContentRegion(this.dbValue);

  /// Database `region` values matched when filtering by this region.
  ///
  /// Single-region filters (`us`, `uk`, `au`) also include two-region entries
  /// containing that region (for example `US_UK`), while keeping `BOTH`
  /// separate.
  List<String> get filterDbValues => switch (this) {
    ContentRegion.us => const ['US', 'US_UK', 'US_AU'],
    ContentRegion.uk => const ['UK', 'US_UK', 'UK_AU'],
    ContentRegion.au => const ['AU', 'US_AU', 'UK_AU'],
    ContentRegion.usUk => const ['US_UK'],
    ContentRegion.usAu => const ['US_AU'],
    ContentRegion.ukAu => const ['UK_AU'],
    ContentRegion.both => const ['BOTH'],
  };

  static ContentRegion fromDb(String? value) {
    return switch (value?.trim().toUpperCase()) {
      'US' => ContentRegion.us,
      'UK' => ContentRegion.uk,
      'AU' => ContentRegion.au,
      'US_UK' => ContentRegion.usUk,
      'US_AU' => ContentRegion.usAu,
      'UK_AU' => ContentRegion.ukAu,
      _ => ContentRegion.both,
    };
  }

  static ContentRegion? fromNullableDb(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return fromDb(value);
  }
}
