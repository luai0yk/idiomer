/// Semantic classification of an entry in `contents.type`.
enum ContentType {
  idiom('idiom'),
  expression('expression'),
  slang('slang'),
  proverb('proverb'),
  saying('saying');

  final String dbValue;

  const ContentType(this.dbValue);

  static ContentType fromDb(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'expression' => ContentType.expression,
      'slang' => ContentType.slang,
      'proverb' => ContentType.proverb,
      'saying' => ContentType.saying,
      _ => ContentType.idiom,
    };
  }
}
