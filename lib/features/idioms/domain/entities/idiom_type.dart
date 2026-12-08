/// Semantic classification of an entry in `idioms.type`.
enum IdiomType {
  idiom('idiom'),
  expression('expression'),
  slang('slang'),
  proverb('proverb');

  final String dbValue;

  const IdiomType(this.dbValue);

  static IdiomType fromDb(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'expression' => IdiomType.expression,
      'slang' => IdiomType.slang,
      'proverb' => IdiomType.proverb,
      _ => IdiomType.idiom,
    };
  }
}
