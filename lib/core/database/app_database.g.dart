// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LanguagesTable extends Languages
    with TableInfo<$LanguagesTable, Language> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LanguagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [code, name, direction];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'languages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Language> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  Language map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Language(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
    );
  }

  @override
  $LanguagesTable createAlias(String alias) {
    return $LanguagesTable(attachedDatabase, alias);
  }
}

class Language extends DataClass implements Insertable<Language> {
  final String code;
  final String name;
  final String direction;
  const Language({
    required this.code,
    required this.name,
    required this.direction,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['direction'] = Variable<String>(direction);
    return map;
  }

  LanguagesCompanion toCompanion(bool nullToAbsent) {
    return LanguagesCompanion(
      code: Value(code),
      name: Value(name),
      direction: Value(direction),
    );
  }

  factory Language.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Language(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      direction: serializer.fromJson<String>(json['direction']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'direction': serializer.toJson<String>(direction),
    };
  }

  Language copyWith({String? code, String? name, String? direction}) =>
      Language(
        code: code ?? this.code,
        name: name ?? this.name,
        direction: direction ?? this.direction,
      );
  Language copyWithCompanion(LanguagesCompanion data) {
    return Language(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      direction: data.direction.present ? data.direction.value : this.direction,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Language(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('direction: $direction')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, name, direction);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Language &&
          other.code == this.code &&
          other.name == this.name &&
          other.direction == this.direction);
}

class LanguagesCompanion extends UpdateCompanion<Language> {
  final Value<String> code;
  final Value<String> name;
  final Value<String> direction;
  final Value<int> rowid;
  const LanguagesCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.direction = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LanguagesCompanion.insert({
    required String code,
    required String name,
    required String direction,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       direction = Value(direction);
  static Insertable<Language> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? direction,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (direction != null) 'direction': direction,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LanguagesCompanion copyWith({
    Value<String>? code,
    Value<String>? name,
    Value<String>? direction,
    Value<int>? rowid,
  }) {
    return LanguagesCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      direction: direction ?? this.direction,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LanguagesCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('direction: $direction, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, displayOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final int displayOrder;
  const Category({required this.id, required this.displayOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      displayOrder: Value(displayOrder),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  Category copyWith({int? id, int? displayOrder}) => Category(
    id: id ?? this.id,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.displayOrder == this.displayOrder);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<int> displayOrder;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.displayOrder = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required int displayOrder,
  }) : displayOrder = Value(displayOrder);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<int>? displayOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayOrder != null) 'display_order': displayOrder,
    });
  }

  CategoriesCompanion copyWith({Value<int>? id, Value<int>? displayOrder}) {
    return CategoriesCompanion(
      id: id ?? this.id,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }
}

class $CategoryTranslationsTable extends CategoryTranslations
    with TableInfo<$CategoryTranslationsTable, CategoryTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES languages (code) ON UPDATE CASCADE ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    languageCode,
    name,
    description,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {categoryId, languageCode},
    {languageCode, name},
  ];
  @override
  CategoryTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
    );
  }

  @override
  $CategoryTranslationsTable createAlias(String alias) {
    return $CategoryTranslationsTable(attachedDatabase, alias);
  }
}

class CategoryTranslation extends DataClass
    implements Insertable<CategoryTranslation> {
  final int id;
  final int categoryId;
  final String languageCode;
  final String name;
  final String? description;
  const CategoryTranslation({
    required this.id,
    required this.categoryId,
    required this.languageCode,
    required this.name,
    this.description,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['language_code'] = Variable<String>(languageCode);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    return map;
  }

  CategoryTranslationsCompanion toCompanion(bool nullToAbsent) {
    return CategoryTranslationsCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      languageCode: Value(languageCode),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
    );
  }

  factory CategoryTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryTranslation(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'languageCode': serializer.toJson<String>(languageCode),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
    };
  }

  CategoryTranslation copyWith({
    int? id,
    int? categoryId,
    String? languageCode,
    String? name,
    Value<String?> description = const Value.absent(),
  }) => CategoryTranslation(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    languageCode: languageCode ?? this.languageCode,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
  );
  CategoryTranslation copyWithCompanion(CategoryTranslationsCompanion data) {
    return CategoryTranslation(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTranslation(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('languageCode: $languageCode, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, languageCode, name, description);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryTranslation &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.languageCode == this.languageCode &&
          other.name == this.name &&
          other.description == this.description);
}

class CategoryTranslationsCompanion
    extends UpdateCompanion<CategoryTranslation> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<String> languageCode;
  final Value<String> name;
  final Value<String?> description;
  const CategoryTranslationsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
  });
  CategoryTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required String languageCode,
    required String name,
    this.description = const Value.absent(),
  }) : categoryId = Value(categoryId),
       languageCode = Value(languageCode),
       name = Value(name);
  static Insertable<CategoryTranslation> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<String>? languageCode,
    Expression<String>? name,
    Expression<String>? description,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (languageCode != null) 'language_code': languageCode,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
    });
  }

  CategoryTranslationsCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<String>? languageCode,
    Value<String>? name,
    Value<String?>? description,
  }) {
    return CategoryTranslationsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      languageCode: languageCode ?? this.languageCode,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('languageCode: $languageCode, ')
          ..write('name: $name, ')
          ..write('description: $description')
          ..write(')'))
        .toString();
  }
}

class $ContentEntriesTable extends ContentEntries
    with TableInfo<$ContentEntriesTable, ContentEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _popularityScoreMeta = const VerificationMeta(
    'popularityScore',
  );
  @override
  late final GeneratedColumn<int> popularityScore = GeneratedColumn<int>(
    'popularity_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('idiom'),
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('BOTH'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, popularityScore, type, region];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contents';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('popularity_score')) {
      context.handle(
        _popularityScoreMeta,
        popularityScore.isAcceptableOrUnknown(
          data['popularity_score']!,
          _popularityScoreMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContentEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      popularityScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}popularity_score'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      )!,
    );
  }

  @override
  $ContentEntriesTable createAlias(String alias) {
    return $ContentEntriesTable(attachedDatabase, alias);
  }
}

class ContentEntry extends DataClass implements Insertable<ContentEntry> {
  final int id;
  final int? popularityScore;
  final String type;
  final String region;
  const ContentEntry({
    required this.id,
    this.popularityScore,
    required this.type,
    required this.region,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || popularityScore != null) {
      map['popularity_score'] = Variable<int>(popularityScore);
    }
    map['type'] = Variable<String>(type);
    map['region'] = Variable<String>(region);
    return map;
  }

  ContentEntriesCompanion toCompanion(bool nullToAbsent) {
    return ContentEntriesCompanion(
      id: Value(id),
      popularityScore: popularityScore == null && nullToAbsent
          ? const Value.absent()
          : Value(popularityScore),
      type: Value(type),
      region: Value(region),
    );
  }

  factory ContentEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentEntry(
      id: serializer.fromJson<int>(json['id']),
      popularityScore: serializer.fromJson<int?>(json['popularityScore']),
      type: serializer.fromJson<String>(json['type']),
      region: serializer.fromJson<String>(json['region']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'popularityScore': serializer.toJson<int?>(popularityScore),
      'type': serializer.toJson<String>(type),
      'region': serializer.toJson<String>(region),
    };
  }

  ContentEntry copyWith({
    int? id,
    Value<int?> popularityScore = const Value.absent(),
    String? type,
    String? region,
  }) => ContentEntry(
    id: id ?? this.id,
    popularityScore: popularityScore.present
        ? popularityScore.value
        : this.popularityScore,
    type: type ?? this.type,
    region: region ?? this.region,
  );
  ContentEntry copyWithCompanion(ContentEntriesCompanion data) {
    return ContentEntry(
      id: data.id.present ? data.id.value : this.id,
      popularityScore: data.popularityScore.present
          ? data.popularityScore.value
          : this.popularityScore,
      type: data.type.present ? data.type.value : this.type,
      region: data.region.present ? data.region.value : this.region,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentEntry(')
          ..write('id: $id, ')
          ..write('popularityScore: $popularityScore, ')
          ..write('type: $type, ')
          ..write('region: $region')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, popularityScore, type, region);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentEntry &&
          other.id == this.id &&
          other.popularityScore == this.popularityScore &&
          other.type == this.type &&
          other.region == this.region);
}

class ContentEntriesCompanion extends UpdateCompanion<ContentEntry> {
  final Value<int> id;
  final Value<int?> popularityScore;
  final Value<String> type;
  final Value<String> region;
  const ContentEntriesCompanion({
    this.id = const Value.absent(),
    this.popularityScore = const Value.absent(),
    this.type = const Value.absent(),
    this.region = const Value.absent(),
  });
  ContentEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.popularityScore = const Value.absent(),
    this.type = const Value.absent(),
    this.region = const Value.absent(),
  });
  static Insertable<ContentEntry> custom({
    Expression<int>? id,
    Expression<int>? popularityScore,
    Expression<String>? type,
    Expression<String>? region,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (popularityScore != null) 'popularity_score': popularityScore,
      if (type != null) 'type': type,
      if (region != null) 'region': region,
    });
  }

  ContentEntriesCompanion copyWith({
    Value<int>? id,
    Value<int?>? popularityScore,
    Value<String>? type,
    Value<String>? region,
  }) {
    return ContentEntriesCompanion(
      id: id ?? this.id,
      popularityScore: popularityScore ?? this.popularityScore,
      type: type ?? this.type,
      region: region ?? this.region,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (popularityScore.present) {
      map['popularity_score'] = Variable<int>(popularityScore.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentEntriesCompanion(')
          ..write('id: $id, ')
          ..write('popularityScore: $popularityScore, ')
          ..write('type: $type, ')
          ..write('region: $region')
          ..write(')'))
        .toString();
  }
}

class $ContentTranslationsTable extends ContentTranslations
    with TableInfo<$ContentTranslationsTable, ContentTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES languages (code) ON UPDATE CASCADE ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _textValueMeta = const VerificationMeta(
    'textValue',
  );
  @override
  late final GeneratedColumn<String> textValue = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    contentId,
    languageCode,
    textValue,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _textValueMeta,
        textValue.isAcceptableOrUnknown(data['text']!, _textValueMeta),
      );
    } else if (isInserting) {
      context.missing(_textValueMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contentId, languageCode},
  ];
  @override
  ContentTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      textValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $ContentTranslationsTable createAlias(String alias) {
    return $ContentTranslationsTable(attachedDatabase, alias);
  }
}

class ContentTranslation extends DataClass
    implements Insertable<ContentTranslation> {
  final int id;
  final int contentId;
  final String languageCode;
  final String textValue;
  final String? notes;
  const ContentTranslation({
    required this.id,
    required this.contentId,
    required this.languageCode,
    required this.textValue,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_id'] = Variable<int>(contentId);
    map['language_code'] = Variable<String>(languageCode);
    map['text'] = Variable<String>(textValue);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ContentTranslationsCompanion toCompanion(bool nullToAbsent) {
    return ContentTranslationsCompanion(
      id: Value(id),
      contentId: Value(contentId),
      languageCode: Value(languageCode),
      textValue: Value(textValue),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory ContentTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentTranslation(
      id: serializer.fromJson<int>(json['id']),
      contentId: serializer.fromJson<int>(json['contentId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      textValue: serializer.fromJson<String>(json['textValue']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentId': serializer.toJson<int>(contentId),
      'languageCode': serializer.toJson<String>(languageCode),
      'textValue': serializer.toJson<String>(textValue),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  ContentTranslation copyWith({
    int? id,
    int? contentId,
    String? languageCode,
    String? textValue,
    Value<String?> notes = const Value.absent(),
  }) => ContentTranslation(
    id: id ?? this.id,
    contentId: contentId ?? this.contentId,
    languageCode: languageCode ?? this.languageCode,
    textValue: textValue ?? this.textValue,
    notes: notes.present ? notes.value : this.notes,
  );
  ContentTranslation copyWithCompanion(ContentTranslationsCompanion data) {
    return ContentTranslation(
      id: data.id.present ? data.id.value : this.id,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      textValue: data.textValue.present ? data.textValue.value : this.textValue,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentTranslation(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('languageCode: $languageCode, ')
          ..write('textValue: $textValue, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, contentId, languageCode, textValue, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentTranslation &&
          other.id == this.id &&
          other.contentId == this.contentId &&
          other.languageCode == this.languageCode &&
          other.textValue == this.textValue &&
          other.notes == this.notes);
}

class ContentTranslationsCompanion extends UpdateCompanion<ContentTranslation> {
  final Value<int> id;
  final Value<int> contentId;
  final Value<String> languageCode;
  final Value<String> textValue;
  final Value<String?> notes;
  const ContentTranslationsCompanion({
    this.id = const Value.absent(),
    this.contentId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.textValue = const Value.absent(),
    this.notes = const Value.absent(),
  });
  ContentTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int contentId,
    required String languageCode,
    required String textValue,
    this.notes = const Value.absent(),
  }) : contentId = Value(contentId),
       languageCode = Value(languageCode),
       textValue = Value(textValue);
  static Insertable<ContentTranslation> custom({
    Expression<int>? id,
    Expression<int>? contentId,
    Expression<String>? languageCode,
    Expression<String>? textValue,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentId != null) 'content_id': contentId,
      if (languageCode != null) 'language_code': languageCode,
      if (textValue != null) 'text': textValue,
      if (notes != null) 'notes': notes,
    });
  }

  ContentTranslationsCompanion copyWith({
    Value<int>? id,
    Value<int>? contentId,
    Value<String>? languageCode,
    Value<String>? textValue,
    Value<String?>? notes,
  }) {
    return ContentTranslationsCompanion(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      languageCode: languageCode ?? this.languageCode,
      textValue: textValue ?? this.textValue,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (textValue.present) {
      map['text'] = Variable<String>(textValue.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('languageCode: $languageCode, ')
          ..write('textValue: $textValue, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $ContentVariantsTable extends ContentVariants
    with TableInfo<$ContentVariantsTable, ContentVariant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentVariantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _variantTextMeta = const VerificationMeta(
    'variantText',
  );
  @override
  late final GeneratedColumn<String> variantText = GeneratedColumn<String>(
    'variant_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contentId, variantText, region];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_variants';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentVariant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('variant_text')) {
      context.handle(
        _variantTextMeta,
        variantText.isAcceptableOrUnknown(
          data['variant_text']!,
          _variantTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantTextMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contentId, variantText},
  ];
  @override
  ContentVariant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentVariant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      variantText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_text'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
    );
  }

  @override
  $ContentVariantsTable createAlias(String alias) {
    return $ContentVariantsTable(attachedDatabase, alias);
  }
}

class ContentVariant extends DataClass implements Insertable<ContentVariant> {
  final int id;
  final int contentId;
  final String variantText;
  final String? region;
  const ContentVariant({
    required this.id,
    required this.contentId,
    required this.variantText,
    this.region,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_id'] = Variable<int>(contentId);
    map['variant_text'] = Variable<String>(variantText);
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    return map;
  }

  ContentVariantsCompanion toCompanion(bool nullToAbsent) {
    return ContentVariantsCompanion(
      id: Value(id),
      contentId: Value(contentId),
      variantText: Value(variantText),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
    );
  }

  factory ContentVariant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentVariant(
      id: serializer.fromJson<int>(json['id']),
      contentId: serializer.fromJson<int>(json['contentId']),
      variantText: serializer.fromJson<String>(json['variantText']),
      region: serializer.fromJson<String?>(json['region']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentId': serializer.toJson<int>(contentId),
      'variantText': serializer.toJson<String>(variantText),
      'region': serializer.toJson<String?>(region),
    };
  }

  ContentVariant copyWith({
    int? id,
    int? contentId,
    String? variantText,
    Value<String?> region = const Value.absent(),
  }) => ContentVariant(
    id: id ?? this.id,
    contentId: contentId ?? this.contentId,
    variantText: variantText ?? this.variantText,
    region: region.present ? region.value : this.region,
  );
  ContentVariant copyWithCompanion(ContentVariantsCompanion data) {
    return ContentVariant(
      id: data.id.present ? data.id.value : this.id,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      variantText: data.variantText.present
          ? data.variantText.value
          : this.variantText,
      region: data.region.present ? data.region.value : this.region,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentVariant(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('variantText: $variantText, ')
          ..write('region: $region')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contentId, variantText, region);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentVariant &&
          other.id == this.id &&
          other.contentId == this.contentId &&
          other.variantText == this.variantText &&
          other.region == this.region);
}

class ContentVariantsCompanion extends UpdateCompanion<ContentVariant> {
  final Value<int> id;
  final Value<int> contentId;
  final Value<String> variantText;
  final Value<String?> region;
  const ContentVariantsCompanion({
    this.id = const Value.absent(),
    this.contentId = const Value.absent(),
    this.variantText = const Value.absent(),
    this.region = const Value.absent(),
  });
  ContentVariantsCompanion.insert({
    this.id = const Value.absent(),
    required int contentId,
    required String variantText,
    this.region = const Value.absent(),
  }) : contentId = Value(contentId),
       variantText = Value(variantText);
  static Insertable<ContentVariant> custom({
    Expression<int>? id,
    Expression<int>? contentId,
    Expression<String>? variantText,
    Expression<String>? region,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentId != null) 'content_id': contentId,
      if (variantText != null) 'variant_text': variantText,
      if (region != null) 'region': region,
    });
  }

  ContentVariantsCompanion copyWith({
    Value<int>? id,
    Value<int>? contentId,
    Value<String>? variantText,
    Value<String?>? region,
  }) {
    return ContentVariantsCompanion(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      variantText: variantText ?? this.variantText,
      region: region ?? this.region,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (variantText.present) {
      map['variant_text'] = Variable<String>(variantText.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentVariantsCompanion(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('variantText: $variantText, ')
          ..write('region: $region')
          ..write(')'))
        .toString();
  }
}

class $DefinitionsTable extends Definitions
    with TableInfo<$DefinitionsTable, Definition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, contentId, displayOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Definition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contentId, displayOrder},
  ];
  @override
  Definition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Definition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $DefinitionsTable createAlias(String alias) {
    return $DefinitionsTable(attachedDatabase, alias);
  }
}

class Definition extends DataClass implements Insertable<Definition> {
  final int id;
  final int contentId;
  final int displayOrder;
  const Definition({
    required this.id,
    required this.contentId,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_id'] = Variable<int>(contentId);
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  DefinitionsCompanion toCompanion(bool nullToAbsent) {
    return DefinitionsCompanion(
      id: Value(id),
      contentId: Value(contentId),
      displayOrder: Value(displayOrder),
    );
  }

  factory Definition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Definition(
      id: serializer.fromJson<int>(json['id']),
      contentId: serializer.fromJson<int>(json['contentId']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentId': serializer.toJson<int>(contentId),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  Definition copyWith({int? id, int? contentId, int? displayOrder}) =>
      Definition(
        id: id ?? this.id,
        contentId: contentId ?? this.contentId,
        displayOrder: displayOrder ?? this.displayOrder,
      );
  Definition copyWithCompanion(DefinitionsCompanion data) {
    return Definition(
      id: data.id.present ? data.id.value : this.id,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Definition(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contentId, displayOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Definition &&
          other.id == this.id &&
          other.contentId == this.contentId &&
          other.displayOrder == this.displayOrder);
}

class DefinitionsCompanion extends UpdateCompanion<Definition> {
  final Value<int> id;
  final Value<int> contentId;
  final Value<int> displayOrder;
  const DefinitionsCompanion({
    this.id = const Value.absent(),
    this.contentId = const Value.absent(),
    this.displayOrder = const Value.absent(),
  });
  DefinitionsCompanion.insert({
    this.id = const Value.absent(),
    required int contentId,
    this.displayOrder = const Value.absent(),
  }) : contentId = Value(contentId);
  static Insertable<Definition> custom({
    Expression<int>? id,
    Expression<int>? contentId,
    Expression<int>? displayOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentId != null) 'content_id': contentId,
      if (displayOrder != null) 'display_order': displayOrder,
    });
  }

  DefinitionsCompanion copyWith({
    Value<int>? id,
    Value<int>? contentId,
    Value<int>? displayOrder,
  }) {
    return DefinitionsCompanion(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }
}

class $DefinitionTranslationsTable extends DefinitionTranslations
    with TableInfo<$DefinitionTranslationsTable, DefinitionTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DefinitionTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _definitionIdMeta = const VerificationMeta(
    'definitionId',
  );
  @override
  late final GeneratedColumn<int> definitionId = GeneratedColumn<int>(
    'definition_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES definitions (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES languages (code) ON UPDATE CASCADE ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _meaningMeta = const VerificationMeta(
    'meaning',
  );
  @override
  late final GeneratedColumn<String> meaning = GeneratedColumn<String>(
    'meaning',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    definitionId,
    languageCode,
    meaning,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'definition_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DefinitionTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('definition_id')) {
      context.handle(
        _definitionIdMeta,
        definitionId.isAcceptableOrUnknown(
          data['definition_id']!,
          _definitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('meaning')) {
      context.handle(
        _meaningMeta,
        meaning.isAcceptableOrUnknown(data['meaning']!, _meaningMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {definitionId, languageCode},
  ];
  @override
  DefinitionTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DefinitionTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      definitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      meaning: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning'],
      )!,
    );
  }

  @override
  $DefinitionTranslationsTable createAlias(String alias) {
    return $DefinitionTranslationsTable(attachedDatabase, alias);
  }
}

class DefinitionTranslation extends DataClass
    implements Insertable<DefinitionTranslation> {
  final int id;
  final int definitionId;
  final String languageCode;
  final String meaning;
  const DefinitionTranslation({
    required this.id,
    required this.definitionId,
    required this.languageCode,
    required this.meaning,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['definition_id'] = Variable<int>(definitionId);
    map['language_code'] = Variable<String>(languageCode);
    map['meaning'] = Variable<String>(meaning);
    return map;
  }

  DefinitionTranslationsCompanion toCompanion(bool nullToAbsent) {
    return DefinitionTranslationsCompanion(
      id: Value(id),
      definitionId: Value(definitionId),
      languageCode: Value(languageCode),
      meaning: Value(meaning),
    );
  }

  factory DefinitionTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DefinitionTranslation(
      id: serializer.fromJson<int>(json['id']),
      definitionId: serializer.fromJson<int>(json['definitionId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      meaning: serializer.fromJson<String>(json['meaning']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'definitionId': serializer.toJson<int>(definitionId),
      'languageCode': serializer.toJson<String>(languageCode),
      'meaning': serializer.toJson<String>(meaning),
    };
  }

  DefinitionTranslation copyWith({
    int? id,
    int? definitionId,
    String? languageCode,
    String? meaning,
  }) => DefinitionTranslation(
    id: id ?? this.id,
    definitionId: definitionId ?? this.definitionId,
    languageCode: languageCode ?? this.languageCode,
    meaning: meaning ?? this.meaning,
  );
  DefinitionTranslation copyWithCompanion(
    DefinitionTranslationsCompanion data,
  ) {
    return DefinitionTranslation(
      id: data.id.present ? data.id.value : this.id,
      definitionId: data.definitionId.present
          ? data.definitionId.value
          : this.definitionId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      meaning: data.meaning.present ? data.meaning.value : this.meaning,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DefinitionTranslation(')
          ..write('id: $id, ')
          ..write('definitionId: $definitionId, ')
          ..write('languageCode: $languageCode, ')
          ..write('meaning: $meaning')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, definitionId, languageCode, meaning);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DefinitionTranslation &&
          other.id == this.id &&
          other.definitionId == this.definitionId &&
          other.languageCode == this.languageCode &&
          other.meaning == this.meaning);
}

class DefinitionTranslationsCompanion
    extends UpdateCompanion<DefinitionTranslation> {
  final Value<int> id;
  final Value<int> definitionId;
  final Value<String> languageCode;
  final Value<String> meaning;
  const DefinitionTranslationsCompanion({
    this.id = const Value.absent(),
    this.definitionId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.meaning = const Value.absent(),
  });
  DefinitionTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int definitionId,
    required String languageCode,
    required String meaning,
  }) : definitionId = Value(definitionId),
       languageCode = Value(languageCode),
       meaning = Value(meaning);
  static Insertable<DefinitionTranslation> custom({
    Expression<int>? id,
    Expression<int>? definitionId,
    Expression<String>? languageCode,
    Expression<String>? meaning,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (definitionId != null) 'definition_id': definitionId,
      if (languageCode != null) 'language_code': languageCode,
      if (meaning != null) 'meaning': meaning,
    });
  }

  DefinitionTranslationsCompanion copyWith({
    Value<int>? id,
    Value<int>? definitionId,
    Value<String>? languageCode,
    Value<String>? meaning,
  }) {
    return DefinitionTranslationsCompanion(
      id: id ?? this.id,
      definitionId: definitionId ?? this.definitionId,
      languageCode: languageCode ?? this.languageCode,
      meaning: meaning ?? this.meaning,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (definitionId.present) {
      map['definition_id'] = Variable<int>(definitionId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (meaning.present) {
      map['meaning'] = Variable<String>(meaning.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DefinitionTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('definitionId: $definitionId, ')
          ..write('languageCode: $languageCode, ')
          ..write('meaning: $meaning')
          ..write(')'))
        .toString();
  }
}

class $ExamplesTable extends Examples with TableInfo<$ExamplesTable, Example> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _definitionIdMeta = const VerificationMeta(
    'definitionId',
  );
  @override
  late final GeneratedColumn<int> definitionId = GeneratedColumn<int>(
    'definition_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES definitions (id) ON UPDATE CASCADE ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    contentId,
    definitionId,
    displayOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'examples';
  @override
  VerificationContext validateIntegrity(
    Insertable<Example> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('definition_id')) {
      context.handle(
        _definitionIdMeta,
        definitionId.isAcceptableOrUnknown(
          data['definition_id']!,
          _definitionIdMeta,
        ),
      );
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {contentId, displayOrder},
  ];
  @override
  Example map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Example(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      definitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_id'],
      ),
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $ExamplesTable createAlias(String alias) {
    return $ExamplesTable(attachedDatabase, alias);
  }
}

class Example extends DataClass implements Insertable<Example> {
  final int id;
  final int contentId;
  final int? definitionId;
  final int displayOrder;
  const Example({
    required this.id,
    required this.contentId,
    this.definitionId,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_id'] = Variable<int>(contentId);
    if (!nullToAbsent || definitionId != null) {
      map['definition_id'] = Variable<int>(definitionId);
    }
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  ExamplesCompanion toCompanion(bool nullToAbsent) {
    return ExamplesCompanion(
      id: Value(id),
      contentId: Value(contentId),
      definitionId: definitionId == null && nullToAbsent
          ? const Value.absent()
          : Value(definitionId),
      displayOrder: Value(displayOrder),
    );
  }

  factory Example.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Example(
      id: serializer.fromJson<int>(json['id']),
      contentId: serializer.fromJson<int>(json['contentId']),
      definitionId: serializer.fromJson<int?>(json['definitionId']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentId': serializer.toJson<int>(contentId),
      'definitionId': serializer.toJson<int?>(definitionId),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  Example copyWith({
    int? id,
    int? contentId,
    Value<int?> definitionId = const Value.absent(),
    int? displayOrder,
  }) => Example(
    id: id ?? this.id,
    contentId: contentId ?? this.contentId,
    definitionId: definitionId.present ? definitionId.value : this.definitionId,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  Example copyWithCompanion(ExamplesCompanion data) {
    return Example(
      id: data.id.present ? data.id.value : this.id,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      definitionId: data.definitionId.present
          ? data.definitionId.value
          : this.definitionId,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Example(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('definitionId: $definitionId, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contentId, definitionId, displayOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Example &&
          other.id == this.id &&
          other.contentId == this.contentId &&
          other.definitionId == this.definitionId &&
          other.displayOrder == this.displayOrder);
}

class ExamplesCompanion extends UpdateCompanion<Example> {
  final Value<int> id;
  final Value<int> contentId;
  final Value<int?> definitionId;
  final Value<int> displayOrder;
  const ExamplesCompanion({
    this.id = const Value.absent(),
    this.contentId = const Value.absent(),
    this.definitionId = const Value.absent(),
    this.displayOrder = const Value.absent(),
  });
  ExamplesCompanion.insert({
    this.id = const Value.absent(),
    required int contentId,
    this.definitionId = const Value.absent(),
    this.displayOrder = const Value.absent(),
  }) : contentId = Value(contentId);
  static Insertable<Example> custom({
    Expression<int>? id,
    Expression<int>? contentId,
    Expression<int>? definitionId,
    Expression<int>? displayOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentId != null) 'content_id': contentId,
      if (definitionId != null) 'definition_id': definitionId,
      if (displayOrder != null) 'display_order': displayOrder,
    });
  }

  ExamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? contentId,
    Value<int?>? definitionId,
    Value<int>? displayOrder,
  }) {
    return ExamplesCompanion(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      definitionId: definitionId ?? this.definitionId,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (definitionId.present) {
      map['definition_id'] = Variable<int>(definitionId.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamplesCompanion(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('definitionId: $definitionId, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }
}

class $ExampleTranslationsTable extends ExampleTranslations
    with TableInfo<$ExampleTranslationsTable, ExampleTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExampleTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _exampleIdMeta = const VerificationMeta(
    'exampleId',
  );
  @override
  late final GeneratedColumn<int> exampleId = GeneratedColumn<int>(
    'example_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES examples (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES languages (code) ON UPDATE CASCADE ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _sentenceMeta = const VerificationMeta(
    'sentence',
  );
  @override
  late final GeneratedColumn<String> sentence = GeneratedColumn<String>(
    'sentence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, exampleId, languageCode, sentence];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'example_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExampleTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('example_id')) {
      context.handle(
        _exampleIdMeta,
        exampleId.isAcceptableOrUnknown(data['example_id']!, _exampleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exampleIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('sentence')) {
      context.handle(
        _sentenceMeta,
        sentence.isAcceptableOrUnknown(data['sentence']!, _sentenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sentenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {exampleId, languageCode},
  ];
  @override
  ExampleTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExampleTranslation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exampleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}example_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      sentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence'],
      )!,
    );
  }

  @override
  $ExampleTranslationsTable createAlias(String alias) {
    return $ExampleTranslationsTable(attachedDatabase, alias);
  }
}

class ExampleTranslation extends DataClass
    implements Insertable<ExampleTranslation> {
  final int id;
  final int exampleId;
  final String languageCode;
  final String sentence;
  const ExampleTranslation({
    required this.id,
    required this.exampleId,
    required this.languageCode,
    required this.sentence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['example_id'] = Variable<int>(exampleId);
    map['language_code'] = Variable<String>(languageCode);
    map['sentence'] = Variable<String>(sentence);
    return map;
  }

  ExampleTranslationsCompanion toCompanion(bool nullToAbsent) {
    return ExampleTranslationsCompanion(
      id: Value(id),
      exampleId: Value(exampleId),
      languageCode: Value(languageCode),
      sentence: Value(sentence),
    );
  }

  factory ExampleTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExampleTranslation(
      id: serializer.fromJson<int>(json['id']),
      exampleId: serializer.fromJson<int>(json['exampleId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      sentence: serializer.fromJson<String>(json['sentence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exampleId': serializer.toJson<int>(exampleId),
      'languageCode': serializer.toJson<String>(languageCode),
      'sentence': serializer.toJson<String>(sentence),
    };
  }

  ExampleTranslation copyWith({
    int? id,
    int? exampleId,
    String? languageCode,
    String? sentence,
  }) => ExampleTranslation(
    id: id ?? this.id,
    exampleId: exampleId ?? this.exampleId,
    languageCode: languageCode ?? this.languageCode,
    sentence: sentence ?? this.sentence,
  );
  ExampleTranslation copyWithCompanion(ExampleTranslationsCompanion data) {
    return ExampleTranslation(
      id: data.id.present ? data.id.value : this.id,
      exampleId: data.exampleId.present ? data.exampleId.value : this.exampleId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      sentence: data.sentence.present ? data.sentence.value : this.sentence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExampleTranslation(')
          ..write('id: $id, ')
          ..write('exampleId: $exampleId, ')
          ..write('languageCode: $languageCode, ')
          ..write('sentence: $sentence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, exampleId, languageCode, sentence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExampleTranslation &&
          other.id == this.id &&
          other.exampleId == this.exampleId &&
          other.languageCode == this.languageCode &&
          other.sentence == this.sentence);
}

class ExampleTranslationsCompanion extends UpdateCompanion<ExampleTranslation> {
  final Value<int> id;
  final Value<int> exampleId;
  final Value<String> languageCode;
  final Value<String> sentence;
  const ExampleTranslationsCompanion({
    this.id = const Value.absent(),
    this.exampleId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.sentence = const Value.absent(),
  });
  ExampleTranslationsCompanion.insert({
    this.id = const Value.absent(),
    required int exampleId,
    required String languageCode,
    required String sentence,
  }) : exampleId = Value(exampleId),
       languageCode = Value(languageCode),
       sentence = Value(sentence);
  static Insertable<ExampleTranslation> custom({
    Expression<int>? id,
    Expression<int>? exampleId,
    Expression<String>? languageCode,
    Expression<String>? sentence,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exampleId != null) 'example_id': exampleId,
      if (languageCode != null) 'language_code': languageCode,
      if (sentence != null) 'sentence': sentence,
    });
  }

  ExampleTranslationsCompanion copyWith({
    Value<int>? id,
    Value<int>? exampleId,
    Value<String>? languageCode,
    Value<String>? sentence,
  }) {
    return ExampleTranslationsCompanion(
      id: id ?? this.id,
      exampleId: exampleId ?? this.exampleId,
      languageCode: languageCode ?? this.languageCode,
      sentence: sentence ?? this.sentence,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exampleId.present) {
      map['example_id'] = Variable<int>(exampleId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (sentence.present) {
      map['sentence'] = Variable<String>(sentence.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExampleTranslationsCompanion(')
          ..write('id: $id, ')
          ..write('exampleId: $exampleId, ')
          ..write('languageCode: $languageCode, ')
          ..write('sentence: $sentence')
          ..write(')'))
        .toString();
  }
}

class $ContentCategoriesTable extends ContentCategories
    with TableInfo<$ContentCategoriesTable, ContentCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContentCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [contentId, categoryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'content_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContentCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {contentId, categoryId};
  @override
  ContentCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContentCategory(
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
    );
  }

  @override
  $ContentCategoriesTable createAlias(String alias) {
    return $ContentCategoriesTable(attachedDatabase, alias);
  }
}

class ContentCategory extends DataClass implements Insertable<ContentCategory> {
  final int contentId;
  final int categoryId;
  const ContentCategory({required this.contentId, required this.categoryId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['content_id'] = Variable<int>(contentId);
    map['category_id'] = Variable<int>(categoryId);
    return map;
  }

  ContentCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ContentCategoriesCompanion(
      contentId: Value(contentId),
      categoryId: Value(categoryId),
    );
  }

  factory ContentCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContentCategory(
      contentId: serializer.fromJson<int>(json['contentId']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'contentId': serializer.toJson<int>(contentId),
      'categoryId': serializer.toJson<int>(categoryId),
    };
  }

  ContentCategory copyWith({int? contentId, int? categoryId}) =>
      ContentCategory(
        contentId: contentId ?? this.contentId,
        categoryId: categoryId ?? this.categoryId,
      );
  ContentCategory copyWithCompanion(ContentCategoriesCompanion data) {
    return ContentCategory(
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContentCategory(')
          ..write('contentId: $contentId, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(contentId, categoryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContentCategory &&
          other.contentId == this.contentId &&
          other.categoryId == this.categoryId);
}

class ContentCategoriesCompanion extends UpdateCompanion<ContentCategory> {
  final Value<int> contentId;
  final Value<int> categoryId;
  final Value<int> rowid;
  const ContentCategoriesCompanion({
    this.contentId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContentCategoriesCompanion.insert({
    required int contentId,
    required int categoryId,
    this.rowid = const Value.absent(),
  }) : contentId = Value(contentId),
       categoryId = Value(categoryId);
  static Insertable<ContentCategory> custom({
    Expression<int>? contentId,
    Expression<int>? categoryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (contentId != null) 'content_id': contentId,
      if (categoryId != null) 'category_id': categoryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContentCategoriesCompanion copyWith({
    Value<int>? contentId,
    Value<int>? categoryId,
    Value<int>? rowid,
  }) {
    return ContentCategoriesCompanion(
      contentId: contentId ?? this.contentId,
      categoryId: categoryId ?? this.categoryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContentCategoriesCompanion(')
          ..write('contentId: $contentId, ')
          ..write('categoryId: $categoryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FavoriteContentsTable extends FavoriteContents
    with TableInfo<$FavoriteContentsTable, FavoriteContent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FavoriteContentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [contentId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'favorite_contents';
  @override
  VerificationContext validateIntegrity(
    Insertable<FavoriteContent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {contentId};
  @override
  FavoriteContent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FavoriteContent(
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FavoriteContentsTable createAlias(String alias) {
    return $FavoriteContentsTable(attachedDatabase, alias);
  }
}

class FavoriteContent extends DataClass implements Insertable<FavoriteContent> {
  final int contentId;
  final DateTime createdAt;
  const FavoriteContent({required this.contentId, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['content_id'] = Variable<int>(contentId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FavoriteContentsCompanion toCompanion(bool nullToAbsent) {
    return FavoriteContentsCompanion(
      contentId: Value(contentId),
      createdAt: Value(createdAt),
    );
  }

  factory FavoriteContent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FavoriteContent(
      contentId: serializer.fromJson<int>(json['contentId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'contentId': serializer.toJson<int>(contentId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FavoriteContent copyWith({int? contentId, DateTime? createdAt}) =>
      FavoriteContent(
        contentId: contentId ?? this.contentId,
        createdAt: createdAt ?? this.createdAt,
      );
  FavoriteContent copyWithCompanion(FavoriteContentsCompanion data) {
    return FavoriteContent(
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteContent(')
          ..write('contentId: $contentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(contentId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FavoriteContent &&
          other.contentId == this.contentId &&
          other.createdAt == this.createdAt);
}

class FavoriteContentsCompanion extends UpdateCompanion<FavoriteContent> {
  final Value<int> contentId;
  final Value<DateTime> createdAt;
  const FavoriteContentsCompanion({
    this.contentId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FavoriteContentsCompanion.insert({
    this.contentId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  static Insertable<FavoriteContent> custom({
    Expression<int>? contentId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (contentId != null) 'content_id': contentId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FavoriteContentsCompanion copyWith({
    Value<int>? contentId,
    Value<DateTime>? createdAt,
  }) {
    return FavoriteContentsCompanion(
      contentId: contentId ?? this.contentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FavoriteContentsCompanion(')
          ..write('contentId: $contentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $FlashcardGroupsTable extends FlashcardGroups
    with TableInfo<$FlashcardGroupsTable, FlashcardGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlashcardGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON UPDATE CASCADE ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    categoryId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flashcard_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<FlashcardGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FlashcardGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FlashcardGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FlashcardGroupsTable createAlias(String alias) {
    return $FlashcardGroupsTable(attachedDatabase, alias);
  }
}

class FlashcardGroup extends DataClass implements Insertable<FlashcardGroup> {
  final int id;
  final String name;

  /// Optional link to the content category that auto-created this group.
  final int? categoryId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const FlashcardGroup({
    required this.id,
    required this.name,
    this.categoryId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FlashcardGroupsCompanion toCompanion(bool nullToAbsent) {
    return FlashcardGroupsCompanion(
      id: Value(id),
      name: Value(name),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FlashcardGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FlashcardGroup(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<int?>(categoryId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FlashcardGroup copyWith({
    int? id,
    String? name,
    Value<int?> categoryId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => FlashcardGroup(
    id: id ?? this.id,
    name: name ?? this.name,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FlashcardGroup copyWithCompanion(FlashcardGroupsCompanion data) {
    return FlashcardGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, categoryId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlashcardGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FlashcardGroupsCompanion extends UpdateCompanion<FlashcardGroup> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> categoryId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const FlashcardGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FlashcardGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<FlashcardGroup> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? categoryId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FlashcardGroupsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? categoryId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return FlashcardGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FlashcardGroupItemsTable extends FlashcardGroupItems
    with TableInfo<$FlashcardGroupItemsTable, FlashcardGroupItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FlashcardGroupItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES flashcard_groups (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, groupId, contentId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'flashcard_group_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<FlashcardGroupItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {groupId, contentId},
  ];
  @override
  FlashcardGroupItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FlashcardGroupItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FlashcardGroupItemsTable createAlias(String alias) {
    return $FlashcardGroupItemsTable(attachedDatabase, alias);
  }
}

class FlashcardGroupItem extends DataClass
    implements Insertable<FlashcardGroupItem> {
  final int id;
  final int groupId;
  final int contentId;
  final DateTime createdAt;
  const FlashcardGroupItem({
    required this.id,
    required this.groupId,
    required this.contentId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['content_id'] = Variable<int>(contentId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FlashcardGroupItemsCompanion toCompanion(bool nullToAbsent) {
    return FlashcardGroupItemsCompanion(
      id: Value(id),
      groupId: Value(groupId),
      contentId: Value(contentId),
      createdAt: Value(createdAt),
    );
  }

  factory FlashcardGroupItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FlashcardGroupItem(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      contentId: serializer.fromJson<int>(json['contentId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'contentId': serializer.toJson<int>(contentId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FlashcardGroupItem copyWith({
    int? id,
    int? groupId,
    int? contentId,
    DateTime? createdAt,
  }) => FlashcardGroupItem(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    contentId: contentId ?? this.contentId,
    createdAt: createdAt ?? this.createdAt,
  );
  FlashcardGroupItem copyWithCompanion(FlashcardGroupItemsCompanion data) {
    return FlashcardGroupItem(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardGroupItem(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contentId: $contentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, groupId, contentId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlashcardGroupItem &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.contentId == this.contentId &&
          other.createdAt == this.createdAt);
}

class FlashcardGroupItemsCompanion extends UpdateCompanion<FlashcardGroupItem> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<int> contentId;
  final Value<DateTime> createdAt;
  const FlashcardGroupItemsCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.contentId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  FlashcardGroupItemsCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required int contentId,
    this.createdAt = const Value.absent(),
  }) : groupId = Value(groupId),
       contentId = Value(contentId);
  static Insertable<FlashcardGroupItem> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<int>? contentId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (contentId != null) 'content_id': contentId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  FlashcardGroupItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<int>? contentId,
    Value<DateTime>? createdAt,
  }) {
    return FlashcardGroupItemsCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      contentId: contentId ?? this.contentId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FlashcardGroupItemsCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('contentId: $contentId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $QuizAttemptsTable extends QuizAttempts
    with TableInfo<$QuizAttemptsTable, QuizAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswersMeta = const VerificationMeta(
    'correctAnswers',
  );
  @override
  late final GeneratedColumn<int> correctAnswers = GeneratedColumn<int>(
    'correct_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _repeatCountMeta = const VerificationMeta(
    'repeatCount',
  );
  @override
  late final GeneratedColumn<int> repeatCount = GeneratedColumn<int>(
    'repeat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    totalQuestions,
    correctAnswers,
    durationSeconds,
    completedAt,
    status,
    repeatCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('correct_answers')) {
      context.handle(
        _correctAnswersMeta,
        correctAnswers.isAcceptableOrUnknown(
          data['correct_answers']!,
          _correctAnswersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswersMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('repeat_count')) {
      context.handle(
        _repeatCountMeta,
        repeatCount.isAcceptableOrUnknown(
          data['repeat_count']!,
          _repeatCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      correctAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answers'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      repeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_count'],
      )!,
    );
  }

  @override
  $QuizAttemptsTable createAlias(String alias) {
    return $QuizAttemptsTable(attachedDatabase, alias);
  }
}

class QuizAttempt extends DataClass implements Insertable<QuizAttempt> {
  final int id;
  final int totalQuestions;
  final int correctAnswers;
  final int durationSeconds;
  final DateTime completedAt;
  final String status;
  final int repeatCount;
  const QuizAttempt({
    required this.id,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.durationSeconds,
    required this.completedAt,
    required this.status,
    required this.repeatCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['status'] = Variable<String>(status);
    map['repeat_count'] = Variable<int>(repeatCount);
    return map;
  }

  QuizAttemptsCompanion toCompanion(bool nullToAbsent) {
    return QuizAttemptsCompanion(
      id: Value(id),
      totalQuestions: Value(totalQuestions),
      correctAnswers: Value(correctAnswers),
      durationSeconds: Value(durationSeconds),
      completedAt: Value(completedAt),
      status: Value(status),
      repeatCount: Value(repeatCount),
    );
  }

  factory QuizAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizAttempt(
      id: serializer.fromJson<int>(json['id']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      status: serializer.fromJson<String>(json['status']),
      repeatCount: serializer.fromJson<int>(json['repeatCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'status': serializer.toJson<String>(status),
      'repeatCount': serializer.toJson<int>(repeatCount),
    };
  }

  QuizAttempt copyWith({
    int? id,
    int? totalQuestions,
    int? correctAnswers,
    int? durationSeconds,
    DateTime? completedAt,
    String? status,
    int? repeatCount,
  }) => QuizAttempt(
    id: id ?? this.id,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    correctAnswers: correctAnswers ?? this.correctAnswers,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    completedAt: completedAt ?? this.completedAt,
    status: status ?? this.status,
    repeatCount: repeatCount ?? this.repeatCount,
  );
  QuizAttempt copyWithCompanion(QuizAttemptsCompanion data) {
    return QuizAttempt(
      id: data.id.present ? data.id.value : this.id,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      status: data.status.present ? data.status.value : this.status,
      repeatCount: data.repeatCount.present
          ? data.repeatCount.value
          : this.repeatCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttempt(')
          ..write('id: $id, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completedAt: $completedAt, ')
          ..write('status: $status, ')
          ..write('repeatCount: $repeatCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    totalQuestions,
    correctAnswers,
    durationSeconds,
    completedAt,
    status,
    repeatCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizAttempt &&
          other.id == this.id &&
          other.totalQuestions == this.totalQuestions &&
          other.correctAnswers == this.correctAnswers &&
          other.durationSeconds == this.durationSeconds &&
          other.completedAt == this.completedAt &&
          other.status == this.status &&
          other.repeatCount == this.repeatCount);
}

class QuizAttemptsCompanion extends UpdateCompanion<QuizAttempt> {
  final Value<int> id;
  final Value<int> totalQuestions;
  final Value<int> correctAnswers;
  final Value<int> durationSeconds;
  final Value<DateTime> completedAt;
  final Value<String> status;
  final Value<int> repeatCount;
  const QuizAttemptsCompanion({
    this.id = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.repeatCount = const Value.absent(),
  });
  QuizAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required int totalQuestions,
    required int correctAnswers,
    required int durationSeconds,
    this.completedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.repeatCount = const Value.absent(),
  }) : totalQuestions = Value(totalQuestions),
       correctAnswers = Value(correctAnswers),
       durationSeconds = Value(durationSeconds);
  static Insertable<QuizAttempt> custom({
    Expression<int>? id,
    Expression<int>? totalQuestions,
    Expression<int>? correctAnswers,
    Expression<int>? durationSeconds,
    Expression<DateTime>? completedAt,
    Expression<String>? status,
    Expression<int>? repeatCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (completedAt != null) 'completed_at': completedAt,
      if (status != null) 'status': status,
      if (repeatCount != null) 'repeat_count': repeatCount,
    });
  }

  QuizAttemptsCompanion copyWith({
    Value<int>? id,
    Value<int>? totalQuestions,
    Value<int>? correctAnswers,
    Value<int>? durationSeconds,
    Value<DateTime>? completedAt,
    Value<String>? status,
    Value<int>? repeatCount,
  }) {
    return QuizAttemptsCompanion(
      id: id ?? this.id,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
      repeatCount: repeatCount ?? this.repeatCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (repeatCount.present) {
      map['repeat_count'] = Variable<int>(repeatCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completedAt: $completedAt, ')
          ..write('status: $status, ')
          ..write('repeatCount: $repeatCount')
          ..write(')'))
        .toString();
  }
}

class $QuizAttemptAnswersTable extends QuizAttemptAnswers
    with TableInfo<$QuizAttemptAnswersTable, QuizAttemptAnswer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizAttemptAnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<int> attemptId = GeneratedColumn<int>(
    'attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES quiz_attempts (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionOrderMeta = const VerificationMeta(
    'questionOrder',
  );
  @override
  late final GeneratedColumn<int> questionOrder = GeneratedColumn<int>(
    'question_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<int> contentId = GeneratedColumn<int>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _selectedContentIdMeta = const VerificationMeta(
    'selectedContentId',
  );
  @override
  late final GeneratedColumn<int> selectedContentId = GeneratedColumn<int>(
    'selected_content_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _correctContentIdMeta = const VerificationMeta(
    'correctContentId',
  );
  @override
  late final GeneratedColumn<int> correctContentId = GeneratedColumn<int>(
    'correct_content_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES contents (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _optionContentIdsMeta = const VerificationMeta(
    'optionContentIds',
  );
  @override
  late final GeneratedColumn<String> optionContentIds = GeneratedColumn<String>(
    'option_content_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    attemptId,
    questionOrder,
    contentId,
    selectedContentId,
    correctContentId,
    optionContentIds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_attempt_answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizAttemptAnswer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptIdMeta);
    }
    if (data.containsKey('question_order')) {
      context.handle(
        _questionOrderMeta,
        questionOrder.isAcceptableOrUnknown(
          data['question_order']!,
          _questionOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionOrderMeta);
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('selected_content_id')) {
      context.handle(
        _selectedContentIdMeta,
        selectedContentId.isAcceptableOrUnknown(
          data['selected_content_id']!,
          _selectedContentIdMeta,
        ),
      );
    }
    if (data.containsKey('correct_content_id')) {
      context.handle(
        _correctContentIdMeta,
        correctContentId.isAcceptableOrUnknown(
          data['correct_content_id']!,
          _correctContentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctContentIdMeta);
    }
    if (data.containsKey('option_content_ids')) {
      context.handle(
        _optionContentIdsMeta,
        optionContentIds.isAcceptableOrUnknown(
          data['option_content_ids']!,
          _optionContentIdsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_optionContentIdsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {attemptId, questionOrder},
  ];
  @override
  QuizAttemptAnswer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizAttemptAnswer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_id'],
      )!,
      questionOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_order'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}content_id'],
      )!,
      selectedContentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_content_id'],
      ),
      correctContentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_content_id'],
      )!,
      optionContentIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}option_content_ids'],
      )!,
    );
  }

  @override
  $QuizAttemptAnswersTable createAlias(String alias) {
    return $QuizAttemptAnswersTable(attachedDatabase, alias);
  }
}

class QuizAttemptAnswer extends DataClass
    implements Insertable<QuizAttemptAnswer> {
  final int id;
  final int attemptId;
  final int questionOrder;
  final int contentId;
  final int? selectedContentId;
  final int correctContentId;

  /// JSON-encoded list of option content IDs preserving the original option order.
  final String optionContentIds;
  const QuizAttemptAnswer({
    required this.id,
    required this.attemptId,
    required this.questionOrder,
    required this.contentId,
    this.selectedContentId,
    required this.correctContentId,
    required this.optionContentIds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['attempt_id'] = Variable<int>(attemptId);
    map['question_order'] = Variable<int>(questionOrder);
    map['content_id'] = Variable<int>(contentId);
    if (!nullToAbsent || selectedContentId != null) {
      map['selected_content_id'] = Variable<int>(selectedContentId);
    }
    map['correct_content_id'] = Variable<int>(correctContentId);
    map['option_content_ids'] = Variable<String>(optionContentIds);
    return map;
  }

  QuizAttemptAnswersCompanion toCompanion(bool nullToAbsent) {
    return QuizAttemptAnswersCompanion(
      id: Value(id),
      attemptId: Value(attemptId),
      questionOrder: Value(questionOrder),
      contentId: Value(contentId),
      selectedContentId: selectedContentId == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedContentId),
      correctContentId: Value(correctContentId),
      optionContentIds: Value(optionContentIds),
    );
  }

  factory QuizAttemptAnswer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizAttemptAnswer(
      id: serializer.fromJson<int>(json['id']),
      attemptId: serializer.fromJson<int>(json['attemptId']),
      questionOrder: serializer.fromJson<int>(json['questionOrder']),
      contentId: serializer.fromJson<int>(json['contentId']),
      selectedContentId: serializer.fromJson<int?>(json['selectedContentId']),
      correctContentId: serializer.fromJson<int>(json['correctContentId']),
      optionContentIds: serializer.fromJson<String>(json['optionContentIds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'attemptId': serializer.toJson<int>(attemptId),
      'questionOrder': serializer.toJson<int>(questionOrder),
      'contentId': serializer.toJson<int>(contentId),
      'selectedContentId': serializer.toJson<int?>(selectedContentId),
      'correctContentId': serializer.toJson<int>(correctContentId),
      'optionContentIds': serializer.toJson<String>(optionContentIds),
    };
  }

  QuizAttemptAnswer copyWith({
    int? id,
    int? attemptId,
    int? questionOrder,
    int? contentId,
    Value<int?> selectedContentId = const Value.absent(),
    int? correctContentId,
    String? optionContentIds,
  }) => QuizAttemptAnswer(
    id: id ?? this.id,
    attemptId: attemptId ?? this.attemptId,
    questionOrder: questionOrder ?? this.questionOrder,
    contentId: contentId ?? this.contentId,
    selectedContentId: selectedContentId.present
        ? selectedContentId.value
        : this.selectedContentId,
    correctContentId: correctContentId ?? this.correctContentId,
    optionContentIds: optionContentIds ?? this.optionContentIds,
  );
  QuizAttemptAnswer copyWithCompanion(QuizAttemptAnswersCompanion data) {
    return QuizAttemptAnswer(
      id: data.id.present ? data.id.value : this.id,
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
      questionOrder: data.questionOrder.present
          ? data.questionOrder.value
          : this.questionOrder,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      selectedContentId: data.selectedContentId.present
          ? data.selectedContentId.value
          : this.selectedContentId,
      correctContentId: data.correctContentId.present
          ? data.correctContentId.value
          : this.correctContentId,
      optionContentIds: data.optionContentIds.present
          ? data.optionContentIds.value
          : this.optionContentIds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptAnswer(')
          ..write('id: $id, ')
          ..write('attemptId: $attemptId, ')
          ..write('questionOrder: $questionOrder, ')
          ..write('contentId: $contentId, ')
          ..write('selectedContentId: $selectedContentId, ')
          ..write('correctContentId: $correctContentId, ')
          ..write('optionContentIds: $optionContentIds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    attemptId,
    questionOrder,
    contentId,
    selectedContentId,
    correctContentId,
    optionContentIds,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizAttemptAnswer &&
          other.id == this.id &&
          other.attemptId == this.attemptId &&
          other.questionOrder == this.questionOrder &&
          other.contentId == this.contentId &&
          other.selectedContentId == this.selectedContentId &&
          other.correctContentId == this.correctContentId &&
          other.optionContentIds == this.optionContentIds);
}

class QuizAttemptAnswersCompanion extends UpdateCompanion<QuizAttemptAnswer> {
  final Value<int> id;
  final Value<int> attemptId;
  final Value<int> questionOrder;
  final Value<int> contentId;
  final Value<int?> selectedContentId;
  final Value<int> correctContentId;
  final Value<String> optionContentIds;
  const QuizAttemptAnswersCompanion({
    this.id = const Value.absent(),
    this.attemptId = const Value.absent(),
    this.questionOrder = const Value.absent(),
    this.contentId = const Value.absent(),
    this.selectedContentId = const Value.absent(),
    this.correctContentId = const Value.absent(),
    this.optionContentIds = const Value.absent(),
  });
  QuizAttemptAnswersCompanion.insert({
    this.id = const Value.absent(),
    required int attemptId,
    required int questionOrder,
    required int contentId,
    this.selectedContentId = const Value.absent(),
    required int correctContentId,
    required String optionContentIds,
  }) : attemptId = Value(attemptId),
       questionOrder = Value(questionOrder),
       contentId = Value(contentId),
       correctContentId = Value(correctContentId),
       optionContentIds = Value(optionContentIds);
  static Insertable<QuizAttemptAnswer> custom({
    Expression<int>? id,
    Expression<int>? attemptId,
    Expression<int>? questionOrder,
    Expression<int>? contentId,
    Expression<int>? selectedContentId,
    Expression<int>? correctContentId,
    Expression<String>? optionContentIds,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attemptId != null) 'attempt_id': attemptId,
      if (questionOrder != null) 'question_order': questionOrder,
      if (contentId != null) 'content_id': contentId,
      if (selectedContentId != null) 'selected_content_id': selectedContentId,
      if (correctContentId != null) 'correct_content_id': correctContentId,
      if (optionContentIds != null) 'option_content_ids': optionContentIds,
    });
  }

  QuizAttemptAnswersCompanion copyWith({
    Value<int>? id,
    Value<int>? attemptId,
    Value<int>? questionOrder,
    Value<int>? contentId,
    Value<int?>? selectedContentId,
    Value<int>? correctContentId,
    Value<String>? optionContentIds,
  }) {
    return QuizAttemptAnswersCompanion(
      id: id ?? this.id,
      attemptId: attemptId ?? this.attemptId,
      questionOrder: questionOrder ?? this.questionOrder,
      contentId: contentId ?? this.contentId,
      selectedContentId: selectedContentId ?? this.selectedContentId,
      correctContentId: correctContentId ?? this.correctContentId,
      optionContentIds: optionContentIds ?? this.optionContentIds,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (attemptId.present) {
      map['attempt_id'] = Variable<int>(attemptId.value);
    }
    if (questionOrder.present) {
      map['question_order'] = Variable<int>(questionOrder.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<int>(contentId.value);
    }
    if (selectedContentId.present) {
      map['selected_content_id'] = Variable<int>(selectedContentId.value);
    }
    if (correctContentId.present) {
      map['correct_content_id'] = Variable<int>(correctContentId.value);
    }
    if (optionContentIds.present) {
      map['option_content_ids'] = Variable<String>(optionContentIds.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptAnswersCompanion(')
          ..write('id: $id, ')
          ..write('attemptId: $attemptId, ')
          ..write('questionOrder: $questionOrder, ')
          ..write('contentId: $contentId, ')
          ..write('selectedContentId: $selectedContentId, ')
          ..write('correctContentId: $correctContentId, ')
          ..write('optionContentIds: $optionContentIds')
          ..write(')'))
        .toString();
  }
}

class $QuizAttemptLogsTable extends QuizAttemptLogs
    with TableInfo<$QuizAttemptLogsTable, QuizAttemptLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizAttemptLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<int> attemptId = GeneratedColumn<int>(
    'attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES quiz_attempts (id) ON UPDATE CASCADE ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _attemptNumberMeta = const VerificationMeta(
    'attemptNumber',
  );
  @override
  late final GeneratedColumn<int> attemptNumber = GeneratedColumn<int>(
    'attempt_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalQuestionsMeta = const VerificationMeta(
    'totalQuestions',
  );
  @override
  late final GeneratedColumn<int> totalQuestions = GeneratedColumn<int>(
    'total_questions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswersMeta = const VerificationMeta(
    'correctAnswers',
  );
  @override
  late final GeneratedColumn<int> correctAnswers = GeneratedColumn<int>(
    'correct_answers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    attemptId,
    attemptNumber,
    totalQuestions,
    correctAnswers,
    durationSeconds,
    status,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_attempt_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizAttemptLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptIdMeta);
    }
    if (data.containsKey('attempt_number')) {
      context.handle(
        _attemptNumberMeta,
        attemptNumber.isAcceptableOrUnknown(
          data['attempt_number']!,
          _attemptNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attemptNumberMeta);
    }
    if (data.containsKey('total_questions')) {
      context.handle(
        _totalQuestionsMeta,
        totalQuestions.isAcceptableOrUnknown(
          data['total_questions']!,
          _totalQuestionsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionsMeta);
    }
    if (data.containsKey('correct_answers')) {
      context.handle(
        _correctAnswersMeta,
        correctAnswers.isAcceptableOrUnknown(
          data['correct_answers']!,
          _correctAnswersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswersMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizAttemptLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizAttemptLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_id'],
      )!,
      attemptNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_number'],
      )!,
      totalQuestions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_questions'],
      )!,
      correctAnswers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answers'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $QuizAttemptLogsTable createAlias(String alias) {
    return $QuizAttemptLogsTable(attachedDatabase, alias);
  }
}

class QuizAttemptLog extends DataClass implements Insertable<QuizAttemptLog> {
  final int id;
  final int attemptId;
  final int attemptNumber;
  final int totalQuestions;
  final int correctAnswers;
  final int durationSeconds;
  final String status;
  final DateTime completedAt;
  const QuizAttemptLog({
    required this.id,
    required this.attemptId,
    required this.attemptNumber,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.durationSeconds,
    required this.status,
    required this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['attempt_id'] = Variable<int>(attemptId);
    map['attempt_number'] = Variable<int>(attemptNumber);
    map['total_questions'] = Variable<int>(totalQuestions);
    map['correct_answers'] = Variable<int>(correctAnswers);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['status'] = Variable<String>(status);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  QuizAttemptLogsCompanion toCompanion(bool nullToAbsent) {
    return QuizAttemptLogsCompanion(
      id: Value(id),
      attemptId: Value(attemptId),
      attemptNumber: Value(attemptNumber),
      totalQuestions: Value(totalQuestions),
      correctAnswers: Value(correctAnswers),
      durationSeconds: Value(durationSeconds),
      status: Value(status),
      completedAt: Value(completedAt),
    );
  }

  factory QuizAttemptLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizAttemptLog(
      id: serializer.fromJson<int>(json['id']),
      attemptId: serializer.fromJson<int>(json['attemptId']),
      attemptNumber: serializer.fromJson<int>(json['attemptNumber']),
      totalQuestions: serializer.fromJson<int>(json['totalQuestions']),
      correctAnswers: serializer.fromJson<int>(json['correctAnswers']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      status: serializer.fromJson<String>(json['status']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'attemptId': serializer.toJson<int>(attemptId),
      'attemptNumber': serializer.toJson<int>(attemptNumber),
      'totalQuestions': serializer.toJson<int>(totalQuestions),
      'correctAnswers': serializer.toJson<int>(correctAnswers),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'status': serializer.toJson<String>(status),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  QuizAttemptLog copyWith({
    int? id,
    int? attemptId,
    int? attemptNumber,
    int? totalQuestions,
    int? correctAnswers,
    int? durationSeconds,
    String? status,
    DateTime? completedAt,
  }) => QuizAttemptLog(
    id: id ?? this.id,
    attemptId: attemptId ?? this.attemptId,
    attemptNumber: attemptNumber ?? this.attemptNumber,
    totalQuestions: totalQuestions ?? this.totalQuestions,
    correctAnswers: correctAnswers ?? this.correctAnswers,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    status: status ?? this.status,
    completedAt: completedAt ?? this.completedAt,
  );
  QuizAttemptLog copyWithCompanion(QuizAttemptLogsCompanion data) {
    return QuizAttemptLog(
      id: data.id.present ? data.id.value : this.id,
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
      attemptNumber: data.attemptNumber.present
          ? data.attemptNumber.value
          : this.attemptNumber,
      totalQuestions: data.totalQuestions.present
          ? data.totalQuestions.value
          : this.totalQuestions,
      correctAnswers: data.correctAnswers.present
          ? data.correctAnswers.value
          : this.correctAnswers,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      status: data.status.present ? data.status.value : this.status,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptLog(')
          ..write('id: $id, ')
          ..write('attemptId: $attemptId, ')
          ..write('attemptNumber: $attemptNumber, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    attemptId,
    attemptNumber,
    totalQuestions,
    correctAnswers,
    durationSeconds,
    status,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizAttemptLog &&
          other.id == this.id &&
          other.attemptId == this.attemptId &&
          other.attemptNumber == this.attemptNumber &&
          other.totalQuestions == this.totalQuestions &&
          other.correctAnswers == this.correctAnswers &&
          other.durationSeconds == this.durationSeconds &&
          other.status == this.status &&
          other.completedAt == this.completedAt);
}

class QuizAttemptLogsCompanion extends UpdateCompanion<QuizAttemptLog> {
  final Value<int> id;
  final Value<int> attemptId;
  final Value<int> attemptNumber;
  final Value<int> totalQuestions;
  final Value<int> correctAnswers;
  final Value<int> durationSeconds;
  final Value<String> status;
  final Value<DateTime> completedAt;
  const QuizAttemptLogsCompanion({
    this.id = const Value.absent(),
    this.attemptId = const Value.absent(),
    this.attemptNumber = const Value.absent(),
    this.totalQuestions = const Value.absent(),
    this.correctAnswers = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
  });
  QuizAttemptLogsCompanion.insert({
    this.id = const Value.absent(),
    required int attemptId,
    required int attemptNumber,
    required int totalQuestions,
    required int correctAnswers,
    required int durationSeconds,
    this.status = const Value.absent(),
    this.completedAt = const Value.absent(),
  }) : attemptId = Value(attemptId),
       attemptNumber = Value(attemptNumber),
       totalQuestions = Value(totalQuestions),
       correctAnswers = Value(correctAnswers),
       durationSeconds = Value(durationSeconds);
  static Insertable<QuizAttemptLog> custom({
    Expression<int>? id,
    Expression<int>? attemptId,
    Expression<int>? attemptNumber,
    Expression<int>? totalQuestions,
    Expression<int>? correctAnswers,
    Expression<int>? durationSeconds,
    Expression<String>? status,
    Expression<DateTime>? completedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attemptId != null) 'attempt_id': attemptId,
      if (attemptNumber != null) 'attempt_number': attemptNumber,
      if (totalQuestions != null) 'total_questions': totalQuestions,
      if (correctAnswers != null) 'correct_answers': correctAnswers,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (status != null) 'status': status,
      if (completedAt != null) 'completed_at': completedAt,
    });
  }

  QuizAttemptLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? attemptId,
    Value<int>? attemptNumber,
    Value<int>? totalQuestions,
    Value<int>? correctAnswers,
    Value<int>? durationSeconds,
    Value<String>? status,
    Value<DateTime>? completedAt,
  }) {
    return QuizAttemptLogsCompanion(
      id: id ?? this.id,
      attemptId: attemptId ?? this.attemptId,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (attemptId.present) {
      map['attempt_id'] = Variable<int>(attemptId.value);
    }
    if (attemptNumber.present) {
      map['attempt_number'] = Variable<int>(attemptNumber.value);
    }
    if (totalQuestions.present) {
      map['total_questions'] = Variable<int>(totalQuestions.value);
    }
    if (correctAnswers.present) {
      map['correct_answers'] = Variable<int>(correctAnswers.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizAttemptLogsCompanion(')
          ..write('id: $id, ')
          ..write('attemptId: $attemptId, ')
          ..write('attemptNumber: $attemptNumber, ')
          ..write('totalQuestions: $totalQuestions, ')
          ..write('correctAnswers: $correctAnswers, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('status: $status, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LanguagesTable languages = $LanguagesTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $CategoryTranslationsTable categoryTranslations =
      $CategoryTranslationsTable(this);
  late final $ContentEntriesTable contentEntries = $ContentEntriesTable(this);
  late final $ContentTranslationsTable contentTranslations =
      $ContentTranslationsTable(this);
  late final $ContentVariantsTable contentVariants = $ContentVariantsTable(
    this,
  );
  late final $DefinitionsTable definitions = $DefinitionsTable(this);
  late final $DefinitionTranslationsTable definitionTranslations =
      $DefinitionTranslationsTable(this);
  late final $ExamplesTable examples = $ExamplesTable(this);
  late final $ExampleTranslationsTable exampleTranslations =
      $ExampleTranslationsTable(this);
  late final $ContentCategoriesTable contentCategories =
      $ContentCategoriesTable(this);
  late final $FavoriteContentsTable favoriteContents = $FavoriteContentsTable(
    this,
  );
  late final $FlashcardGroupsTable flashcardGroups = $FlashcardGroupsTable(
    this,
  );
  late final $FlashcardGroupItemsTable flashcardGroupItems =
      $FlashcardGroupItemsTable(this);
  late final $QuizAttemptsTable quizAttempts = $QuizAttemptsTable(this);
  late final $QuizAttemptAnswersTable quizAttemptAnswers =
      $QuizAttemptAnswersTable(this);
  late final $QuizAttemptLogsTable quizAttemptLogs = $QuizAttemptLogsTable(
    this,
  );
  late final Index idxCategoryTranslationsLang = Index(
    'idx_category_translations_lang',
    'CREATE INDEX idx_category_translations_lang ON category_translations (language_code, category_id)',
  );
  late final Index idxContentsPopularityScore = Index(
    'idx_contents_popularity_score',
    'CREATE INDEX idx_contents_popularity_score ON contents (popularity_score)',
  );
  late final Index idxContentsTypeRegion = Index(
    'idx_contents_type_region',
    'CREATE INDEX idx_contents_type_region ON contents (type, region, popularity_score)',
  );
  late final Index idxContentCategoriesCategoryContent = Index(
    'idx_content_categories_category_content',
    'CREATE INDEX idx_content_categories_category_content ON content_categories (category_id, content_id)',
  );
  late final Index flashcardGroupItemsGroupIdx = Index(
    'flashcard_group_items_group_idx',
    'CREATE INDEX flashcard_group_items_group_idx ON flashcard_group_items (group_id)',
  );
  late final Index flashcardGroupItemsContentIdx = Index(
    'flashcard_group_items_content_idx',
    'CREATE INDEX flashcard_group_items_content_idx ON flashcard_group_items (content_id)',
  );
  late final Index quizAttemptsCompletedAtIdx = Index(
    'quiz_attempts_completed_at_idx',
    'CREATE INDEX quiz_attempts_completed_at_idx ON quiz_attempts (completed_at DESC)',
  );
  late final Index quizAttemptAnswersAttemptIdx = Index(
    'quiz_attempt_answers_attempt_idx',
    'CREATE INDEX quiz_attempt_answers_attempt_idx ON quiz_attempt_answers (attempt_id)',
  );
  late final Index quizAttemptLogsAttemptIdx = Index(
    'quiz_attempt_logs_attempt_idx',
    'CREATE INDEX quiz_attempt_logs_attempt_idx ON quiz_attempt_logs (attempt_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    languages,
    categories,
    categoryTranslations,
    contentEntries,
    contentTranslations,
    contentVariants,
    definitions,
    definitionTranslations,
    examples,
    exampleTranslations,
    contentCategories,
    favoriteContents,
    flashcardGroups,
    flashcardGroupItems,
    quizAttempts,
    quizAttemptAnswers,
    quizAttemptLogs,
    idxCategoryTranslationsLang,
    idxContentsPopularityScore,
    idxContentsTypeRegion,
    idxContentCategoriesCategoryContent,
    flashcardGroupItemsGroupIdx,
    flashcardGroupItemsContentIdx,
    quizAttemptsCompletedAtIdx,
    quizAttemptAnswersAttemptIdx,
    quizAttemptLogsAttemptIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('category_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('category_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'languages',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('category_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('content_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('content_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'languages',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('content_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('content_variants', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('content_variants', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('definitions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('definitions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'definitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('definition_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'definitions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('definition_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'languages',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('definition_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('examples', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('examples', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'definitions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('examples', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'definitions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('examples', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'examples',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('example_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'examples',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('example_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'languages',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('example_translations', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('content_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('content_categories', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('content_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('content_categories', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('favorite_contents', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('favorite_contents', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('flashcard_groups', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('flashcard_groups', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'flashcard_groups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('flashcard_group_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'flashcard_groups',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('flashcard_group_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('flashcard_group_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('flashcard_group_items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_attempts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_attempts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'contents',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('quiz_attempt_answers', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_attempts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('quiz_attempt_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_attempts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('quiz_attempt_logs', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$LanguagesTableCreateCompanionBuilder =
    LanguagesCompanion Function({
      required String code,
      required String name,
      required String direction,
      Value<int> rowid,
    });
typedef $$LanguagesTableUpdateCompanionBuilder =
    LanguagesCompanion Function({
      Value<String> code,
      Value<String> name,
      Value<String> direction,
      Value<int> rowid,
    });

final class $$LanguagesTableReferences
    extends BaseReferences<_$AppDatabase, $LanguagesTable, Language> {
  $$LanguagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $CategoryTranslationsTable,
    List<CategoryTranslation>
  >
  _categoryTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.categoryTranslations,
        aliasName: 'languages__code__category_translations__language_code',
      );

  $$CategoryTranslationsTableProcessedTableManager
  get categoryTranslationsRefs {
    final manager =
        $$CategoryTranslationsTableTableManager(
          $_db,
          $_db.categoryTranslations,
        ).filter(
          (f) => f.languageCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _categoryTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ContentTranslationsTable,
    List<ContentTranslation>
  >
  _contentTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.contentTranslations,
        aliasName: 'languages__code__content_translations__language_code',
      );

  $$ContentTranslationsTableProcessedTableManager get contentTranslationsRefs {
    final manager =
        $$ContentTranslationsTableTableManager(
          $_db,
          $_db.contentTranslations,
        ).filter(
          (f) => f.languageCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _contentTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DefinitionTranslationsTable,
    List<DefinitionTranslation>
  >
  _definitionTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.definitionTranslations,
        aliasName: 'languages__code__definition_translations__language_code',
      );

  $$DefinitionTranslationsTableProcessedTableManager
  get definitionTranslationsRefs {
    final manager =
        $$DefinitionTranslationsTableTableManager(
          $_db,
          $_db.definitionTranslations,
        ).filter(
          (f) => f.languageCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _definitionTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ExampleTranslationsTable,
    List<ExampleTranslation>
  >
  _exampleTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.exampleTranslations,
        aliasName: 'languages__code__example_translations__language_code',
      );

  $$ExampleTranslationsTableProcessedTableManager get exampleTranslationsRefs {
    final manager =
        $$ExampleTranslationsTableTableManager(
          $_db,
          $_db.exampleTranslations,
        ).filter(
          (f) => f.languageCode.code.sqlEquals($_itemColumn<String>('code')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _exampleTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LanguagesTableFilterComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> categoryTranslationsRefs(
    Expression<bool> Function($$CategoryTranslationsTableFilterComposer f) f,
  ) {
    final $$CategoryTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.categoryTranslations,
      getReferencedColumn: (t) => t.languageCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.categoryTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contentTranslationsRefs(
    Expression<bool> Function($$ContentTranslationsTableFilterComposer f) f,
  ) {
    final $$ContentTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.contentTranslations,
      getReferencedColumn: (t) => t.languageCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.contentTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> definitionTranslationsRefs(
    Expression<bool> Function($$DefinitionTranslationsTableFilterComposer f) f,
  ) {
    final $$DefinitionTranslationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.definitionTranslations,
          getReferencedColumn: (t) => t.languageCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DefinitionTranslationsTableFilterComposer(
                $db: $db,
                $table: $db.definitionTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> exampleTranslationsRefs(
    Expression<bool> Function($$ExampleTranslationsTableFilterComposer f) f,
  ) {
    final $$ExampleTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.exampleTranslations,
      getReferencedColumn: (t) => t.languageCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExampleTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.exampleTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LanguagesTableOrderingComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LanguagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LanguagesTable> {
  $$LanguagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  Expression<T> categoryTranslationsRefs<T extends Object>(
    Expression<T> Function($$CategoryTranslationsTableAnnotationComposer a) f,
  ) {
    final $$CategoryTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.categoryTranslations,
          getReferencedColumn: (t) => t.languageCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoryTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.categoryTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> contentTranslationsRefs<T extends Object>(
    Expression<T> Function($$ContentTranslationsTableAnnotationComposer a) f,
  ) {
    final $$ContentTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.contentTranslations,
          getReferencedColumn: (t) => t.languageCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ContentTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.contentTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> definitionTranslationsRefs<T extends Object>(
    Expression<T> Function($$DefinitionTranslationsTableAnnotationComposer a) f,
  ) {
    final $$DefinitionTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.definitionTranslations,
          getReferencedColumn: (t) => t.languageCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DefinitionTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.definitionTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> exampleTranslationsRefs<T extends Object>(
    Expression<T> Function($$ExampleTranslationsTableAnnotationComposer a) f,
  ) {
    final $$ExampleTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.code,
          referencedTable: $db.exampleTranslations,
          getReferencedColumn: (t) => t.languageCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExampleTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.exampleTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LanguagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LanguagesTable,
          Language,
          $$LanguagesTableFilterComposer,
          $$LanguagesTableOrderingComposer,
          $$LanguagesTableAnnotationComposer,
          $$LanguagesTableCreateCompanionBuilder,
          $$LanguagesTableUpdateCompanionBuilder,
          (Language, $$LanguagesTableReferences),
          Language,
          PrefetchHooks Function({
            bool categoryTranslationsRefs,
            bool contentTranslationsRefs,
            bool definitionTranslationsRefs,
            bool exampleTranslationsRefs,
          })
        > {
  $$LanguagesTableTableManager(_$AppDatabase db, $LanguagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LanguagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LanguagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LanguagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LanguagesCompanion(
                code: code,
                name: name,
                direction: direction,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String name,
                required String direction,
                Value<int> rowid = const Value.absent(),
              }) => LanguagesCompanion.insert(
                code: code,
                name: name,
                direction: direction,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LanguagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryTranslationsRefs = false,
                contentTranslationsRefs = false,
                definitionTranslationsRefs = false,
                exampleTranslationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (categoryTranslationsRefs) db.categoryTranslations,
                    if (contentTranslationsRefs) db.contentTranslations,
                    if (definitionTranslationsRefs) db.definitionTranslations,
                    if (exampleTranslationsRefs) db.exampleTranslations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (categoryTranslationsRefs)
                        await $_getPrefetchedData<
                          Language,
                          $LanguagesTable,
                          CategoryTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$LanguagesTableReferences
                              ._categoryTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LanguagesTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.languageCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (contentTranslationsRefs)
                        await $_getPrefetchedData<
                          Language,
                          $LanguagesTable,
                          ContentTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$LanguagesTableReferences
                              ._contentTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LanguagesTableReferences(
                                db,
                                table,
                                p0,
                              ).contentTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.languageCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (definitionTranslationsRefs)
                        await $_getPrefetchedData<
                          Language,
                          $LanguagesTable,
                          DefinitionTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$LanguagesTableReferences
                              ._definitionTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LanguagesTableReferences(
                                db,
                                table,
                                p0,
                              ).definitionTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.languageCode == item.code,
                              ),
                          typedResults: items,
                        ),
                      if (exampleTranslationsRefs)
                        await $_getPrefetchedData<
                          Language,
                          $LanguagesTable,
                          ExampleTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$LanguagesTableReferences
                              ._exampleTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LanguagesTableReferences(
                                db,
                                table,
                                p0,
                              ).exampleTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.languageCode == item.code,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LanguagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LanguagesTable,
      Language,
      $$LanguagesTableFilterComposer,
      $$LanguagesTableOrderingComposer,
      $$LanguagesTableAnnotationComposer,
      $$LanguagesTableCreateCompanionBuilder,
      $$LanguagesTableUpdateCompanionBuilder,
      (Language, $$LanguagesTableReferences),
      Language,
      PrefetchHooks Function({
        bool categoryTranslationsRefs,
        bool contentTranslationsRefs,
        bool definitionTranslationsRefs,
        bool exampleTranslationsRefs,
      })
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({Value<int> id, required int displayOrder});
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({Value<int> id, Value<int> displayOrder});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $CategoryTranslationsTable,
    List<CategoryTranslation>
  >
  _categoryTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.categoryTranslations,
        aliasName: 'categories__id__category_translations__category_id',
      );

  $$CategoryTranslationsTableProcessedTableManager
  get categoryTranslationsRefs {
    final manager = $$CategoryTranslationsTableTableManager(
      $_db,
      $_db.categoryTranslations,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _categoryTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ContentCategoriesTable, List<ContentCategory>>
  _contentCategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.contentCategories,
        aliasName: 'categories__id__content_categories__category_id',
      );

  $$ContentCategoriesTableProcessedTableManager get contentCategoriesRefs {
    final manager = $$ContentCategoriesTableTableManager(
      $_db,
      $_db.contentCategories,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _contentCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FlashcardGroupsTable, List<FlashcardGroup>>
  _flashcardGroupsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.flashcardGroups,
    aliasName: 'categories__id__flashcard_groups__category_id',
  );

  $$FlashcardGroupsTableProcessedTableManager get flashcardGroupsRefs {
    final manager = $$FlashcardGroupsTableTableManager(
      $_db,
      $_db.flashcardGroups,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _flashcardGroupsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> categoryTranslationsRefs(
    Expression<bool> Function($$CategoryTranslationsTableFilterComposer f) f,
  ) {
    final $$CategoryTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryTranslations,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.categoryTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contentCategoriesRefs(
    Expression<bool> Function($$ContentCategoriesTableFilterComposer f) f,
  ) {
    final $$ContentCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contentCategories,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.contentCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> flashcardGroupsRefs(
    Expression<bool> Function($$FlashcardGroupsTableFilterComposer f) f,
  ) {
    final $$FlashcardGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcardGroups,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupsTableFilterComposer(
            $db: $db,
            $table: $db.flashcardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  Expression<T> categoryTranslationsRefs<T extends Object>(
    Expression<T> Function($$CategoryTranslationsTableAnnotationComposer a) f,
  ) {
    final $$CategoryTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.categoryTranslations,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoryTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.categoryTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> contentCategoriesRefs<T extends Object>(
    Expression<T> Function($$ContentCategoriesTableAnnotationComposer a) f,
  ) {
    final $$ContentCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.contentCategories,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ContentCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.contentCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> flashcardGroupsRefs<T extends Object>(
    Expression<T> Function($$FlashcardGroupsTableAnnotationComposer a) f,
  ) {
    final $$FlashcardGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcardGroups,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.flashcardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({
            bool categoryTranslationsRefs,
            bool contentCategoriesRefs,
            bool flashcardGroupsRefs,
          })
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => CategoriesCompanion(id: id, displayOrder: displayOrder),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int displayOrder,
              }) => CategoriesCompanion.insert(
                id: id,
                displayOrder: displayOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryTranslationsRefs = false,
                contentCategoriesRefs = false,
                flashcardGroupsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (categoryTranslationsRefs) db.categoryTranslations,
                    if (contentCategoriesRefs) db.contentCategories,
                    if (flashcardGroupsRefs) db.flashcardGroups,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (categoryTranslationsRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          CategoryTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._categoryTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (contentCategoriesRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          ContentCategory
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._contentCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).contentCategoriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (flashcardGroupsRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          FlashcardGroup
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._flashcardGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).flashcardGroupsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({
        bool categoryTranslationsRefs,
        bool contentCategoriesRefs,
        bool flashcardGroupsRefs,
      })
    >;
typedef $$CategoryTranslationsTableCreateCompanionBuilder =
    CategoryTranslationsCompanion Function({
      Value<int> id,
      required int categoryId,
      required String languageCode,
      required String name,
      Value<String?> description,
    });
typedef $$CategoryTranslationsTableUpdateCompanionBuilder =
    CategoryTranslationsCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<String> languageCode,
      Value<String> name,
      Value<String?> description,
    });

final class $$CategoryTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CategoryTranslationsTable,
          CategoryTranslation
        > {
  $$CategoryTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('category_translations__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LanguagesTable _languageCodeTable(_$AppDatabase db) => db.languages
      .createAlias('category_translations__language_code__languages__code');

  $$LanguagesTableProcessedTableManager get languageCode {
    final $_column = $_itemColumn<String>('language_code')!;

    final manager = $$LanguagesTableTableManager(
      $_db,
      $_db.languages,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_languageCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CategoryTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryTranslationsTable> {
  $$CategoryTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableFilterComposer get languageCode {
    final $$LanguagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableFilterComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryTranslationsTable> {
  $$CategoryTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableOrderingComposer get languageCode {
    final $$LanguagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableOrderingComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryTranslationsTable> {
  $$CategoryTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableAnnotationComposer get languageCode {
    final $$LanguagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableAnnotationComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryTranslationsTable,
          CategoryTranslation,
          $$CategoryTranslationsTableFilterComposer,
          $$CategoryTranslationsTableOrderingComposer,
          $$CategoryTranslationsTableAnnotationComposer,
          $$CategoryTranslationsTableCreateCompanionBuilder,
          $$CategoryTranslationsTableUpdateCompanionBuilder,
          (CategoryTranslation, $$CategoryTranslationsTableReferences),
          CategoryTranslation,
          PrefetchHooks Function({bool categoryId, bool languageCode})
        > {
  $$CategoryTranslationsTableTableManager(
    _$AppDatabase db,
    $CategoryTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CategoryTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
              }) => CategoryTranslationsCompanion(
                id: id,
                categoryId: categoryId,
                languageCode: languageCode,
                name: name,
                description: description,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                required String languageCode,
                required String name,
                Value<String?> description = const Value.absent(),
              }) => CategoryTranslationsCompanion.insert(
                id: id,
                categoryId: categoryId,
                languageCode: languageCode,
                name: name,
                description: description,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CategoryTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false, languageCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable:
                                    $$CategoryTranslationsTableReferences
                                        ._categoryIdTable(db),
                                referencedColumn:
                                    $$CategoryTranslationsTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (languageCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.languageCode,
                                referencedTable:
                                    $$CategoryTranslationsTableReferences
                                        ._languageCodeTable(db),
                                referencedColumn:
                                    $$CategoryTranslationsTableReferences
                                        ._languageCodeTable(db)
                                        .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CategoryTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryTranslationsTable,
      CategoryTranslation,
      $$CategoryTranslationsTableFilterComposer,
      $$CategoryTranslationsTableOrderingComposer,
      $$CategoryTranslationsTableAnnotationComposer,
      $$CategoryTranslationsTableCreateCompanionBuilder,
      $$CategoryTranslationsTableUpdateCompanionBuilder,
      (CategoryTranslation, $$CategoryTranslationsTableReferences),
      CategoryTranslation,
      PrefetchHooks Function({bool categoryId, bool languageCode})
    >;
typedef $$ContentEntriesTableCreateCompanionBuilder =
    ContentEntriesCompanion Function({
      Value<int> id,
      Value<int?> popularityScore,
      Value<String> type,
      Value<String> region,
    });
typedef $$ContentEntriesTableUpdateCompanionBuilder =
    ContentEntriesCompanion Function({
      Value<int> id,
      Value<int?> popularityScore,
      Value<String> type,
      Value<String> region,
    });

final class $$ContentEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $ContentEntriesTable, ContentEntry> {
  $$ContentEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $ContentTranslationsTable,
    List<ContentTranslation>
  >
  _contentTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.contentTranslations,
        aliasName: 'contents__id__content_translations__content_id',
      );

  $$ContentTranslationsTableProcessedTableManager get contentTranslationsRefs {
    final manager = $$ContentTranslationsTableTableManager(
      $_db,
      $_db.contentTranslations,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _contentTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ContentVariantsTable, List<ContentVariant>>
  _contentVariantsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.contentVariants,
    aliasName: 'contents__id__content_variants__content_id',
  );

  $$ContentVariantsTableProcessedTableManager get contentVariantsRefs {
    final manager = $$ContentVariantsTableTableManager(
      $_db,
      $_db.contentVariants,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _contentVariantsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DefinitionsTable, List<Definition>>
  _definitionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.definitions,
    aliasName: 'contents__id__definitions__content_id',
  );

  $$DefinitionsTableProcessedTableManager get definitionsRefs {
    final manager = $$DefinitionsTableTableManager(
      $_db,
      $_db.definitions,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_definitionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamplesTable, List<Example>> _examplesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.examples,
    aliasName: 'contents__id__examples__content_id',
  );

  $$ExamplesTableProcessedTableManager get examplesRefs {
    final manager = $$ExamplesTableTableManager(
      $_db,
      $_db.examples,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_examplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ContentCategoriesTable, List<ContentCategory>>
  _contentCategoriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.contentCategories,
        aliasName: 'contents__id__content_categories__content_id',
      );

  $$ContentCategoriesTableProcessedTableManager get contentCategoriesRefs {
    final manager = $$ContentCategoriesTableTableManager(
      $_db,
      $_db.contentCategories,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _contentCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FavoriteContentsTable, List<FavoriteContent>>
  _favoriteContentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.favoriteContents,
    aliasName: 'contents__id__favorite_contents__content_id',
  );

  $$FavoriteContentsTableProcessedTableManager get favoriteContentsRefs {
    final manager = $$FavoriteContentsTableTableManager(
      $_db,
      $_db.favoriteContents,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _favoriteContentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $FlashcardGroupItemsTable,
    List<FlashcardGroupItem>
  >
  _flashcardGroupItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.flashcardGroupItems,
        aliasName: 'contents__id__flashcard_group_items__content_id',
      );

  $$FlashcardGroupItemsTableProcessedTableManager get flashcardGroupItemsRefs {
    final manager = $$FlashcardGroupItemsTableTableManager(
      $_db,
      $_db.flashcardGroupItems,
    ).filter((f) => f.contentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _flashcardGroupItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContentEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ContentEntriesTable> {
  $$ContentEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get popularityScore => $composableBuilder(
    column: $table.popularityScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> contentTranslationsRefs(
    Expression<bool> Function($$ContentTranslationsTableFilterComposer f) f,
  ) {
    final $$ContentTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contentTranslations,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.contentTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contentVariantsRefs(
    Expression<bool> Function($$ContentVariantsTableFilterComposer f) f,
  ) {
    final $$ContentVariantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contentVariants,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentVariantsTableFilterComposer(
            $db: $db,
            $table: $db.contentVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> definitionsRefs(
    Expression<bool> Function($$DefinitionsTableFilterComposer f) f,
  ) {
    final $$DefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> examplesRefs(
    Expression<bool> Function($$ExamplesTableFilterComposer f) f,
  ) {
    final $$ExamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableFilterComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> contentCategoriesRefs(
    Expression<bool> Function($$ContentCategoriesTableFilterComposer f) f,
  ) {
    final $$ContentCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contentCategories,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.contentCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> favoriteContentsRefs(
    Expression<bool> Function($$FavoriteContentsTableFilterComposer f) f,
  ) {
    final $$FavoriteContentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favoriteContents,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoriteContentsTableFilterComposer(
            $db: $db,
            $table: $db.favoriteContents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> flashcardGroupItemsRefs(
    Expression<bool> Function($$FlashcardGroupItemsTableFilterComposer f) f,
  ) {
    final $$FlashcardGroupItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcardGroupItems,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupItemsTableFilterComposer(
            $db: $db,
            $table: $db.flashcardGroupItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContentEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentEntriesTable> {
  $$ContentEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get popularityScore => $composableBuilder(
    column: $table.popularityScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContentEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentEntriesTable> {
  $$ContentEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get popularityScore => $composableBuilder(
    column: $table.popularityScore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  Expression<T> contentTranslationsRefs<T extends Object>(
    Expression<T> Function($$ContentTranslationsTableAnnotationComposer a) f,
  ) {
    final $$ContentTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.contentTranslations,
          getReferencedColumn: (t) => t.contentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ContentTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.contentTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> contentVariantsRefs<T extends Object>(
    Expression<T> Function($$ContentVariantsTableAnnotationComposer a) f,
  ) {
    final $$ContentVariantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contentVariants,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentVariantsTableAnnotationComposer(
            $db: $db,
            $table: $db.contentVariants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> definitionsRefs<T extends Object>(
    Expression<T> Function($$DefinitionsTableAnnotationComposer a) f,
  ) {
    final $$DefinitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> examplesRefs<T extends Object>(
    Expression<T> Function($$ExamplesTableAnnotationComposer a) f,
  ) {
    final $$ExamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> contentCategoriesRefs<T extends Object>(
    Expression<T> Function($$ContentCategoriesTableAnnotationComposer a) f,
  ) {
    final $$ContentCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.contentCategories,
          getReferencedColumn: (t) => t.contentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ContentCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.contentCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> favoriteContentsRefs<T extends Object>(
    Expression<T> Function($$FavoriteContentsTableAnnotationComposer a) f,
  ) {
    final $$FavoriteContentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.favoriteContents,
      getReferencedColumn: (t) => t.contentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FavoriteContentsTableAnnotationComposer(
            $db: $db,
            $table: $db.favoriteContents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> flashcardGroupItemsRefs<T extends Object>(
    Expression<T> Function($$FlashcardGroupItemsTableAnnotationComposer a) f,
  ) {
    final $$FlashcardGroupItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.flashcardGroupItems,
          getReferencedColumn: (t) => t.contentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FlashcardGroupItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.flashcardGroupItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ContentEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentEntriesTable,
          ContentEntry,
          $$ContentEntriesTableFilterComposer,
          $$ContentEntriesTableOrderingComposer,
          $$ContentEntriesTableAnnotationComposer,
          $$ContentEntriesTableCreateCompanionBuilder,
          $$ContentEntriesTableUpdateCompanionBuilder,
          (ContentEntry, $$ContentEntriesTableReferences),
          ContentEntry,
          PrefetchHooks Function({
            bool contentTranslationsRefs,
            bool contentVariantsRefs,
            bool definitionsRefs,
            bool examplesRefs,
            bool contentCategoriesRefs,
            bool favoriteContentsRefs,
            bool flashcardGroupItemsRefs,
          })
        > {
  $$ContentEntriesTableTableManager(
    _$AppDatabase db,
    $ContentEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> popularityScore = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> region = const Value.absent(),
              }) => ContentEntriesCompanion(
                id: id,
                popularityScore: popularityScore,
                type: type,
                region: region,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> popularityScore = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> region = const Value.absent(),
              }) => ContentEntriesCompanion.insert(
                id: id,
                popularityScore: popularityScore,
                type: type,
                region: region,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ContentEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                contentTranslationsRefs = false,
                contentVariantsRefs = false,
                definitionsRefs = false,
                examplesRefs = false,
                contentCategoriesRefs = false,
                favoriteContentsRefs = false,
                flashcardGroupItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (contentTranslationsRefs) db.contentTranslations,
                    if (contentVariantsRefs) db.contentVariants,
                    if (definitionsRefs) db.definitions,
                    if (examplesRefs) db.examples,
                    if (contentCategoriesRefs) db.contentCategories,
                    if (favoriteContentsRefs) db.favoriteContents,
                    if (flashcardGroupItemsRefs) db.flashcardGroupItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (contentTranslationsRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          ContentTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._contentTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).contentTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (contentVariantsRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          ContentVariant
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._contentVariantsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).contentVariantsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (definitionsRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          Definition
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._definitionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).definitionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (examplesRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          Example
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._examplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).examplesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (contentCategoriesRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          ContentCategory
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._contentCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).contentCategoriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (favoriteContentsRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          FavoriteContent
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._favoriteContentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).favoriteContentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (flashcardGroupItemsRefs)
                        await $_getPrefetchedData<
                          ContentEntry,
                          $ContentEntriesTable,
                          FlashcardGroupItem
                        >(
                          currentTable: table,
                          referencedTable: $$ContentEntriesTableReferences
                              ._flashcardGroupItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContentEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).flashcardGroupItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.contentId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ContentEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentEntriesTable,
      ContentEntry,
      $$ContentEntriesTableFilterComposer,
      $$ContentEntriesTableOrderingComposer,
      $$ContentEntriesTableAnnotationComposer,
      $$ContentEntriesTableCreateCompanionBuilder,
      $$ContentEntriesTableUpdateCompanionBuilder,
      (ContentEntry, $$ContentEntriesTableReferences),
      ContentEntry,
      PrefetchHooks Function({
        bool contentTranslationsRefs,
        bool contentVariantsRefs,
        bool definitionsRefs,
        bool examplesRefs,
        bool contentCategoriesRefs,
        bool favoriteContentsRefs,
        bool flashcardGroupItemsRefs,
      })
    >;
typedef $$ContentTranslationsTableCreateCompanionBuilder =
    ContentTranslationsCompanion Function({
      Value<int> id,
      required int contentId,
      required String languageCode,
      required String textValue,
      Value<String?> notes,
    });
typedef $$ContentTranslationsTableUpdateCompanionBuilder =
    ContentTranslationsCompanion Function({
      Value<int> id,
      Value<int> contentId,
      Value<String> languageCode,
      Value<String> textValue,
      Value<String?> notes,
    });

final class $$ContentTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ContentTranslationsTable,
          ContentTranslation
        > {
  $$ContentTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('content_translations__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LanguagesTable _languageCodeTable(_$AppDatabase db) => db.languages
      .createAlias('content_translations__language_code__languages__code');

  $$LanguagesTableProcessedTableManager get languageCode {
    final $_column = $_itemColumn<String>('language_code')!;

    final manager = $$LanguagesTableTableManager(
      $_db,
      $_db.languages,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_languageCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ContentTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $ContentTranslationsTable> {
  $$ContentTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textValue => $composableBuilder(
    column: $table.textValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableFilterComposer get languageCode {
    final $$LanguagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableFilterComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentTranslationsTable> {
  $$ContentTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textValue => $composableBuilder(
    column: $table.textValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableOrderingComposer get languageCode {
    final $$LanguagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableOrderingComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentTranslationsTable> {
  $$ContentTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get textValue =>
      $composableBuilder(column: $table.textValue, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableAnnotationComposer get languageCode {
    final $$LanguagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableAnnotationComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentTranslationsTable,
          ContentTranslation,
          $$ContentTranslationsTableFilterComposer,
          $$ContentTranslationsTableOrderingComposer,
          $$ContentTranslationsTableAnnotationComposer,
          $$ContentTranslationsTableCreateCompanionBuilder,
          $$ContentTranslationsTableUpdateCompanionBuilder,
          (ContentTranslation, $$ContentTranslationsTableReferences),
          ContentTranslation,
          PrefetchHooks Function({bool contentId, bool languageCode})
        > {
  $$ContentTranslationsTableTableManager(
    _$AppDatabase db,
    $ContentTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ContentTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> textValue = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => ContentTranslationsCompanion(
                id: id,
                contentId: contentId,
                languageCode: languageCode,
                textValue: textValue,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int contentId,
                required String languageCode,
                required String textValue,
                Value<String?> notes = const Value.absent(),
              }) => ContentTranslationsCompanion.insert(
                id: id,
                contentId: contentId,
                languageCode: languageCode,
                textValue: textValue,
                notes: notes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ContentTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({contentId = false, languageCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (contentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.contentId,
                                referencedTable:
                                    $$ContentTranslationsTableReferences
                                        ._contentIdTable(db),
                                referencedColumn:
                                    $$ContentTranslationsTableReferences
                                        ._contentIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (languageCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.languageCode,
                                referencedTable:
                                    $$ContentTranslationsTableReferences
                                        ._languageCodeTable(db),
                                referencedColumn:
                                    $$ContentTranslationsTableReferences
                                        ._languageCodeTable(db)
                                        .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContentTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentTranslationsTable,
      ContentTranslation,
      $$ContentTranslationsTableFilterComposer,
      $$ContentTranslationsTableOrderingComposer,
      $$ContentTranslationsTableAnnotationComposer,
      $$ContentTranslationsTableCreateCompanionBuilder,
      $$ContentTranslationsTableUpdateCompanionBuilder,
      (ContentTranslation, $$ContentTranslationsTableReferences),
      ContentTranslation,
      PrefetchHooks Function({bool contentId, bool languageCode})
    >;
typedef $$ContentVariantsTableCreateCompanionBuilder =
    ContentVariantsCompanion Function({
      Value<int> id,
      required int contentId,
      required String variantText,
      Value<String?> region,
    });
typedef $$ContentVariantsTableUpdateCompanionBuilder =
    ContentVariantsCompanion Function({
      Value<int> id,
      Value<int> contentId,
      Value<String> variantText,
      Value<String?> region,
    });

final class $$ContentVariantsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ContentVariantsTable, ContentVariant> {
  $$ContentVariantsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('content_variants__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ContentVariantsTableFilterComposer
    extends Composer<_$AppDatabase, $ContentVariantsTable> {
  $$ContentVariantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantText => $composableBuilder(
    column: $table.variantText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentVariantsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentVariantsTable> {
  $$ContentVariantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantText => $composableBuilder(
    column: $table.variantText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentVariantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentVariantsTable> {
  $$ContentVariantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get variantText => $composableBuilder(
    column: $table.variantText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentVariantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentVariantsTable,
          ContentVariant,
          $$ContentVariantsTableFilterComposer,
          $$ContentVariantsTableOrderingComposer,
          $$ContentVariantsTableAnnotationComposer,
          $$ContentVariantsTableCreateCompanionBuilder,
          $$ContentVariantsTableUpdateCompanionBuilder,
          (ContentVariant, $$ContentVariantsTableReferences),
          ContentVariant,
          PrefetchHooks Function({bool contentId})
        > {
  $$ContentVariantsTableTableManager(
    _$AppDatabase db,
    $ContentVariantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentVariantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentVariantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentVariantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<String> variantText = const Value.absent(),
                Value<String?> region = const Value.absent(),
              }) => ContentVariantsCompanion(
                id: id,
                contentId: contentId,
                variantText: variantText,
                region: region,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int contentId,
                required String variantText,
                Value<String?> region = const Value.absent(),
              }) => ContentVariantsCompanion.insert(
                id: id,
                contentId: contentId,
                variantText: variantText,
                region: region,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ContentVariantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({contentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (contentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.contentId,
                                referencedTable:
                                    $$ContentVariantsTableReferences
                                        ._contentIdTable(db),
                                referencedColumn:
                                    $$ContentVariantsTableReferences
                                        ._contentIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContentVariantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentVariantsTable,
      ContentVariant,
      $$ContentVariantsTableFilterComposer,
      $$ContentVariantsTableOrderingComposer,
      $$ContentVariantsTableAnnotationComposer,
      $$ContentVariantsTableCreateCompanionBuilder,
      $$ContentVariantsTableUpdateCompanionBuilder,
      (ContentVariant, $$ContentVariantsTableReferences),
      ContentVariant,
      PrefetchHooks Function({bool contentId})
    >;
typedef $$DefinitionsTableCreateCompanionBuilder =
    DefinitionsCompanion Function({
      Value<int> id,
      required int contentId,
      Value<int> displayOrder,
    });
typedef $$DefinitionsTableUpdateCompanionBuilder =
    DefinitionsCompanion Function({
      Value<int> id,
      Value<int> contentId,
      Value<int> displayOrder,
    });

final class $$DefinitionsTableReferences
    extends BaseReferences<_$AppDatabase, $DefinitionsTable, Definition> {
  $$DefinitionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) =>
      db.contentEntries.createAlias('definitions__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $DefinitionTranslationsTable,
    List<DefinitionTranslation>
  >
  _definitionTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.definitionTranslations,
        aliasName: 'definitions__id__definition_translations__definition_id',
      );

  $$DefinitionTranslationsTableProcessedTableManager
  get definitionTranslationsRefs {
    final manager = $$DefinitionTranslationsTableTableManager(
      $_db,
      $_db.definitionTranslations,
    ).filter((f) => f.definitionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _definitionTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExamplesTable, List<Example>> _examplesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.examples,
    aliasName: 'definitions__id__examples__definition_id',
  );

  $$ExamplesTableProcessedTableManager get examplesRefs {
    final manager = $$ExamplesTableTableManager(
      $_db,
      $_db.examples,
    ).filter((f) => f.definitionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_examplesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $DefinitionsTable> {
  $$DefinitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> definitionTranslationsRefs(
    Expression<bool> Function($$DefinitionTranslationsTableFilterComposer f) f,
  ) {
    final $$DefinitionTranslationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.definitionTranslations,
          getReferencedColumn: (t) => t.definitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DefinitionTranslationsTableFilterComposer(
                $db: $db,
                $table: $db.definitionTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> examplesRefs(
    Expression<bool> Function($$ExamplesTableFilterComposer f) f,
  ) {
    final $$ExamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.definitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableFilterComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DefinitionsTable> {
  $$DefinitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DefinitionsTable> {
  $$DefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> definitionTranslationsRefs<T extends Object>(
    Expression<T> Function($$DefinitionTranslationsTableAnnotationComposer a) f,
  ) {
    final $$DefinitionTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.definitionTranslations,
          getReferencedColumn: (t) => t.definitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DefinitionTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.definitionTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> examplesRefs<T extends Object>(
    Expression<T> Function($$ExamplesTableAnnotationComposer a) f,
  ) {
    final $$ExamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.definitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DefinitionsTable,
          Definition,
          $$DefinitionsTableFilterComposer,
          $$DefinitionsTableOrderingComposer,
          $$DefinitionsTableAnnotationComposer,
          $$DefinitionsTableCreateCompanionBuilder,
          $$DefinitionsTableUpdateCompanionBuilder,
          (Definition, $$DefinitionsTableReferences),
          Definition,
          PrefetchHooks Function({
            bool contentId,
            bool definitionTranslationsRefs,
            bool examplesRefs,
          })
        > {
  $$DefinitionsTableTableManager(_$AppDatabase db, $DefinitionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DefinitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DefinitionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => DefinitionsCompanion(
                id: id,
                contentId: contentId,
                displayOrder: displayOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int contentId,
                Value<int> displayOrder = const Value.absent(),
              }) => DefinitionsCompanion.insert(
                id: id,
                contentId: contentId,
                displayOrder: displayOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                contentId = false,
                definitionTranslationsRefs = false,
                examplesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (definitionTranslationsRefs) db.definitionTranslations,
                    if (examplesRefs) db.examples,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (contentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.contentId,
                                    referencedTable:
                                        $$DefinitionsTableReferences
                                            ._contentIdTable(db),
                                    referencedColumn:
                                        $$DefinitionsTableReferences
                                            ._contentIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (definitionTranslationsRefs)
                        await $_getPrefetchedData<
                          Definition,
                          $DefinitionsTable,
                          DefinitionTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$DefinitionsTableReferences
                              ._definitionTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).definitionTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.definitionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (examplesRefs)
                        await $_getPrefetchedData<
                          Definition,
                          $DefinitionsTable,
                          Example
                        >(
                          currentTable: table,
                          referencedTable: $$DefinitionsTableReferences
                              ._examplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).examplesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.definitionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DefinitionsTable,
      Definition,
      $$DefinitionsTableFilterComposer,
      $$DefinitionsTableOrderingComposer,
      $$DefinitionsTableAnnotationComposer,
      $$DefinitionsTableCreateCompanionBuilder,
      $$DefinitionsTableUpdateCompanionBuilder,
      (Definition, $$DefinitionsTableReferences),
      Definition,
      PrefetchHooks Function({
        bool contentId,
        bool definitionTranslationsRefs,
        bool examplesRefs,
      })
    >;
typedef $$DefinitionTranslationsTableCreateCompanionBuilder =
    DefinitionTranslationsCompanion Function({
      Value<int> id,
      required int definitionId,
      required String languageCode,
      required String meaning,
    });
typedef $$DefinitionTranslationsTableUpdateCompanionBuilder =
    DefinitionTranslationsCompanion Function({
      Value<int> id,
      Value<int> definitionId,
      Value<String> languageCode,
      Value<String> meaning,
    });

final class $$DefinitionTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DefinitionTranslationsTable,
          DefinitionTranslation
        > {
  $$DefinitionTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DefinitionsTable _definitionIdTable(_$AppDatabase db) => db
      .definitions
      .createAlias('definition_translations__definition_id__definitions__id');

  $$DefinitionsTableProcessedTableManager get definitionId {
    final $_column = $_itemColumn<int>('definition_id')!;

    final manager = $$DefinitionsTableTableManager(
      $_db,
      $_db.definitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_definitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LanguagesTable _languageCodeTable(_$AppDatabase db) => db.languages
      .createAlias('definition_translations__language_code__languages__code');

  $$LanguagesTableProcessedTableManager get languageCode {
    final $_column = $_itemColumn<String>('language_code')!;

    final manager = $$LanguagesTableTableManager(
      $_db,
      $_db.languages,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_languageCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DefinitionTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $DefinitionTranslationsTable> {
  $$DefinitionTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnFilters(column),
  );

  $$DefinitionsTableFilterComposer get definitionId {
    final $$DefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.definitionId,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableFilterComposer get languageCode {
    final $$LanguagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableFilterComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DefinitionTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $DefinitionTranslationsTable> {
  $$DefinitionTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaning => $composableBuilder(
    column: $table.meaning,
    builder: (column) => ColumnOrderings(column),
  );

  $$DefinitionsTableOrderingComposer get definitionId {
    final $$DefinitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.definitionId,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableOrderingComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableOrderingComposer get languageCode {
    final $$LanguagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableOrderingComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DefinitionTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DefinitionTranslationsTable> {
  $$DefinitionTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get meaning =>
      $composableBuilder(column: $table.meaning, builder: (column) => column);

  $$DefinitionsTableAnnotationComposer get definitionId {
    final $$DefinitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.definitionId,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableAnnotationComposer get languageCode {
    final $$LanguagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableAnnotationComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DefinitionTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DefinitionTranslationsTable,
          DefinitionTranslation,
          $$DefinitionTranslationsTableFilterComposer,
          $$DefinitionTranslationsTableOrderingComposer,
          $$DefinitionTranslationsTableAnnotationComposer,
          $$DefinitionTranslationsTableCreateCompanionBuilder,
          $$DefinitionTranslationsTableUpdateCompanionBuilder,
          (DefinitionTranslation, $$DefinitionTranslationsTableReferences),
          DefinitionTranslation,
          PrefetchHooks Function({bool definitionId, bool languageCode})
        > {
  $$DefinitionTranslationsTableTableManager(
    _$AppDatabase db,
    $DefinitionTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DefinitionTranslationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DefinitionTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DefinitionTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> definitionId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> meaning = const Value.absent(),
              }) => DefinitionTranslationsCompanion(
                id: id,
                definitionId: definitionId,
                languageCode: languageCode,
                meaning: meaning,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int definitionId,
                required String languageCode,
                required String meaning,
              }) => DefinitionTranslationsCompanion.insert(
                id: id,
                definitionId: definitionId,
                languageCode: languageCode,
                meaning: meaning,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DefinitionTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({definitionId = false, languageCode = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (definitionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.definitionId,
                                    referencedTable:
                                        $$DefinitionTranslationsTableReferences
                                            ._definitionIdTable(db),
                                    referencedColumn:
                                        $$DefinitionTranslationsTableReferences
                                            ._definitionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (languageCode) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.languageCode,
                                    referencedTable:
                                        $$DefinitionTranslationsTableReferences
                                            ._languageCodeTable(db),
                                    referencedColumn:
                                        $$DefinitionTranslationsTableReferences
                                            ._languageCodeTable(db)
                                            .code,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$DefinitionTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DefinitionTranslationsTable,
      DefinitionTranslation,
      $$DefinitionTranslationsTableFilterComposer,
      $$DefinitionTranslationsTableOrderingComposer,
      $$DefinitionTranslationsTableAnnotationComposer,
      $$DefinitionTranslationsTableCreateCompanionBuilder,
      $$DefinitionTranslationsTableUpdateCompanionBuilder,
      (DefinitionTranslation, $$DefinitionTranslationsTableReferences),
      DefinitionTranslation,
      PrefetchHooks Function({bool definitionId, bool languageCode})
    >;
typedef $$ExamplesTableCreateCompanionBuilder =
    ExamplesCompanion Function({
      Value<int> id,
      required int contentId,
      Value<int?> definitionId,
      Value<int> displayOrder,
    });
typedef $$ExamplesTableUpdateCompanionBuilder =
    ExamplesCompanion Function({
      Value<int> id,
      Value<int> contentId,
      Value<int?> definitionId,
      Value<int> displayOrder,
    });

final class $$ExamplesTableReferences
    extends BaseReferences<_$AppDatabase, $ExamplesTable, Example> {
  $$ExamplesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) =>
      db.contentEntries.createAlias('examples__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DefinitionsTable _definitionIdTable(_$AppDatabase db) =>
      db.definitions.createAlias('examples__definition_id__definitions__id');

  $$DefinitionsTableProcessedTableManager? get definitionId {
    final $_column = $_itemColumn<int>('definition_id');
    if ($_column == null) return null;
    final manager = $$DefinitionsTableTableManager(
      $_db,
      $_db.definitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_definitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ExampleTranslationsTable,
    List<ExampleTranslation>
  >
  _exampleTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.exampleTranslations,
        aliasName: 'examples__id__example_translations__example_id',
      );

  $$ExampleTranslationsTableProcessedTableManager get exampleTranslationsRefs {
    final manager = $$ExampleTranslationsTableTableManager(
      $_db,
      $_db.exampleTranslations,
    ).filter((f) => f.exampleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _exampleTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExamplesTableFilterComposer
    extends Composer<_$AppDatabase, $ExamplesTable> {
  $$ExamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DefinitionsTableFilterComposer get definitionId {
    final $$DefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.definitionId,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> exampleTranslationsRefs(
    Expression<bool> Function($$ExampleTranslationsTableFilterComposer f) f,
  ) {
    final $$ExampleTranslationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exampleTranslations,
      getReferencedColumn: (t) => t.exampleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExampleTranslationsTableFilterComposer(
            $db: $db,
            $table: $db.exampleTranslations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamplesTable> {
  $$ExamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DefinitionsTableOrderingComposer get definitionId {
    final $$DefinitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.definitionId,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableOrderingComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamplesTable> {
  $$ExamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DefinitionsTableAnnotationComposer get definitionId {
    final $$DefinitionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.definitionId,
      referencedTable: $db.definitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DefinitionsTableAnnotationComposer(
            $db: $db,
            $table: $db.definitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> exampleTranslationsRefs<T extends Object>(
    Expression<T> Function($$ExampleTranslationsTableAnnotationComposer a) f,
  ) {
    final $$ExampleTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exampleTranslations,
          getReferencedColumn: (t) => t.exampleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExampleTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.exampleTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamplesTable,
          Example,
          $$ExamplesTableFilterComposer,
          $$ExamplesTableOrderingComposer,
          $$ExamplesTableAnnotationComposer,
          $$ExamplesTableCreateCompanionBuilder,
          $$ExamplesTableUpdateCompanionBuilder,
          (Example, $$ExamplesTableReferences),
          Example,
          PrefetchHooks Function({
            bool contentId,
            bool definitionId,
            bool exampleTranslationsRefs,
          })
        > {
  $$ExamplesTableTableManager(_$AppDatabase db, $ExamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<int?> definitionId = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => ExamplesCompanion(
                id: id,
                contentId: contentId,
                definitionId: definitionId,
                displayOrder: displayOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int contentId,
                Value<int?> definitionId = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
              }) => ExamplesCompanion.insert(
                id: id,
                contentId: contentId,
                definitionId: definitionId,
                displayOrder: displayOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                contentId = false,
                definitionId = false,
                exampleTranslationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (exampleTranslationsRefs) db.exampleTranslations,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (contentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.contentId,
                                    referencedTable: $$ExamplesTableReferences
                                        ._contentIdTable(db),
                                    referencedColumn: $$ExamplesTableReferences
                                        ._contentIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (definitionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.definitionId,
                                    referencedTable: $$ExamplesTableReferences
                                        ._definitionIdTable(db),
                                    referencedColumn: $$ExamplesTableReferences
                                        ._definitionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (exampleTranslationsRefs)
                        await $_getPrefetchedData<
                          Example,
                          $ExamplesTable,
                          ExampleTranslation
                        >(
                          currentTable: table,
                          referencedTable: $$ExamplesTableReferences
                              ._exampleTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExamplesTableReferences(
                                db,
                                table,
                                p0,
                              ).exampleTranslationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exampleId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamplesTable,
      Example,
      $$ExamplesTableFilterComposer,
      $$ExamplesTableOrderingComposer,
      $$ExamplesTableAnnotationComposer,
      $$ExamplesTableCreateCompanionBuilder,
      $$ExamplesTableUpdateCompanionBuilder,
      (Example, $$ExamplesTableReferences),
      Example,
      PrefetchHooks Function({
        bool contentId,
        bool definitionId,
        bool exampleTranslationsRefs,
      })
    >;
typedef $$ExampleTranslationsTableCreateCompanionBuilder =
    ExampleTranslationsCompanion Function({
      Value<int> id,
      required int exampleId,
      required String languageCode,
      required String sentence,
    });
typedef $$ExampleTranslationsTableUpdateCompanionBuilder =
    ExampleTranslationsCompanion Function({
      Value<int> id,
      Value<int> exampleId,
      Value<String> languageCode,
      Value<String> sentence,
    });

final class $$ExampleTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExampleTranslationsTable,
          ExampleTranslation
        > {
  $$ExampleTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExamplesTable _exampleIdTable(_$AppDatabase db) =>
      db.examples.createAlias('example_translations__example_id__examples__id');

  $$ExamplesTableProcessedTableManager get exampleId {
    final $_column = $_itemColumn<int>('example_id')!;

    final manager = $$ExamplesTableTableManager(
      $_db,
      $_db.examples,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exampleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LanguagesTable _languageCodeTable(_$AppDatabase db) => db.languages
      .createAlias('example_translations__language_code__languages__code');

  $$LanguagesTableProcessedTableManager get languageCode {
    final $_column = $_itemColumn<String>('language_code')!;

    final manager = $$LanguagesTableTableManager(
      $_db,
      $_db.languages,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_languageCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExampleTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $ExampleTranslationsTable> {
  $$ExampleTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnFilters(column),
  );

  $$ExamplesTableFilterComposer get exampleId {
    final $$ExamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exampleId,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableFilterComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableFilterComposer get languageCode {
    final $$LanguagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableFilterComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExampleTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExampleTranslationsTable> {
  $$ExampleTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExamplesTableOrderingComposer get exampleId {
    final $$ExamplesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exampleId,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableOrderingComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableOrderingComposer get languageCode {
    final $$LanguagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableOrderingComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExampleTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExampleTranslationsTable> {
  $$ExampleTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sentence =>
      $composableBuilder(column: $table.sentence, builder: (column) => column);

  $$ExamplesTableAnnotationComposer get exampleId {
    final $$ExamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exampleId,
      referencedTable: $db.examples,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.examples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LanguagesTableAnnotationComposer get languageCode {
    final $$LanguagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.languageCode,
      referencedTable: $db.languages,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LanguagesTableAnnotationComposer(
            $db: $db,
            $table: $db.languages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExampleTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExampleTranslationsTable,
          ExampleTranslation,
          $$ExampleTranslationsTableFilterComposer,
          $$ExampleTranslationsTableOrderingComposer,
          $$ExampleTranslationsTableAnnotationComposer,
          $$ExampleTranslationsTableCreateCompanionBuilder,
          $$ExampleTranslationsTableUpdateCompanionBuilder,
          (ExampleTranslation, $$ExampleTranslationsTableReferences),
          ExampleTranslation,
          PrefetchHooks Function({bool exampleId, bool languageCode})
        > {
  $$ExampleTranslationsTableTableManager(
    _$AppDatabase db,
    $ExampleTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExampleTranslationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExampleTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExampleTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> exampleId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> sentence = const Value.absent(),
              }) => ExampleTranslationsCompanion(
                id: id,
                exampleId: exampleId,
                languageCode: languageCode,
                sentence: sentence,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int exampleId,
                required String languageCode,
                required String sentence,
              }) => ExampleTranslationsCompanion.insert(
                id: id,
                exampleId: exampleId,
                languageCode: languageCode,
                sentence: sentence,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExampleTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({exampleId = false, languageCode = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (exampleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.exampleId,
                                referencedTable:
                                    $$ExampleTranslationsTableReferences
                                        ._exampleIdTable(db),
                                referencedColumn:
                                    $$ExampleTranslationsTableReferences
                                        ._exampleIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (languageCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.languageCode,
                                referencedTable:
                                    $$ExampleTranslationsTableReferences
                                        ._languageCodeTable(db),
                                referencedColumn:
                                    $$ExampleTranslationsTableReferences
                                        ._languageCodeTable(db)
                                        .code,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExampleTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExampleTranslationsTable,
      ExampleTranslation,
      $$ExampleTranslationsTableFilterComposer,
      $$ExampleTranslationsTableOrderingComposer,
      $$ExampleTranslationsTableAnnotationComposer,
      $$ExampleTranslationsTableCreateCompanionBuilder,
      $$ExampleTranslationsTableUpdateCompanionBuilder,
      (ExampleTranslation, $$ExampleTranslationsTableReferences),
      ExampleTranslation,
      PrefetchHooks Function({bool exampleId, bool languageCode})
    >;
typedef $$ContentCategoriesTableCreateCompanionBuilder =
    ContentCategoriesCompanion Function({
      required int contentId,
      required int categoryId,
      Value<int> rowid,
    });
typedef $$ContentCategoriesTableUpdateCompanionBuilder =
    ContentCategoriesCompanion Function({
      Value<int> contentId,
      Value<int> categoryId,
      Value<int> rowid,
    });

final class $$ContentCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ContentCategoriesTable,
          ContentCategory
        > {
  $$ContentCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('content_categories__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('content_categories__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ContentCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ContentCategoriesTable> {
  $$ContentCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ContentCategoriesTable> {
  $$ContentCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContentCategoriesTable> {
  $$ContentCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContentCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContentCategoriesTable,
          ContentCategory,
          $$ContentCategoriesTableFilterComposer,
          $$ContentCategoriesTableOrderingComposer,
          $$ContentCategoriesTableAnnotationComposer,
          $$ContentCategoriesTableCreateCompanionBuilder,
          $$ContentCategoriesTableUpdateCompanionBuilder,
          (ContentCategory, $$ContentCategoriesTableReferences),
          ContentCategory,
          PrefetchHooks Function({bool contentId, bool categoryId})
        > {
  $$ContentCategoriesTableTableManager(
    _$AppDatabase db,
    $ContentCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContentCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContentCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContentCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> contentId = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContentCategoriesCompanion(
                contentId: contentId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int contentId,
                required int categoryId,
                Value<int> rowid = const Value.absent(),
              }) => ContentCategoriesCompanion.insert(
                contentId: contentId,
                categoryId: categoryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ContentCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({contentId = false, categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (contentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.contentId,
                                referencedTable:
                                    $$ContentCategoriesTableReferences
                                        ._contentIdTable(db),
                                referencedColumn:
                                    $$ContentCategoriesTableReferences
                                        ._contentIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (categoryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoryId,
                                referencedTable:
                                    $$ContentCategoriesTableReferences
                                        ._categoryIdTable(db),
                                referencedColumn:
                                    $$ContentCategoriesTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContentCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContentCategoriesTable,
      ContentCategory,
      $$ContentCategoriesTableFilterComposer,
      $$ContentCategoriesTableOrderingComposer,
      $$ContentCategoriesTableAnnotationComposer,
      $$ContentCategoriesTableCreateCompanionBuilder,
      $$ContentCategoriesTableUpdateCompanionBuilder,
      (ContentCategory, $$ContentCategoriesTableReferences),
      ContentCategory,
      PrefetchHooks Function({bool contentId, bool categoryId})
    >;
typedef $$FavoriteContentsTableCreateCompanionBuilder =
    FavoriteContentsCompanion Function({
      Value<int> contentId,
      Value<DateTime> createdAt,
    });
typedef $$FavoriteContentsTableUpdateCompanionBuilder =
    FavoriteContentsCompanion Function({
      Value<int> contentId,
      Value<DateTime> createdAt,
    });

final class $$FavoriteContentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $FavoriteContentsTable, FavoriteContent> {
  $$FavoriteContentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('favorite_contents__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FavoriteContentsTableFilterComposer
    extends Composer<_$AppDatabase, $FavoriteContentsTable> {
  $$FavoriteContentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoriteContentsTableOrderingComposer
    extends Composer<_$AppDatabase, $FavoriteContentsTable> {
  $$FavoriteContentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoriteContentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FavoriteContentsTable> {
  $$FavoriteContentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FavoriteContentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FavoriteContentsTable,
          FavoriteContent,
          $$FavoriteContentsTableFilterComposer,
          $$FavoriteContentsTableOrderingComposer,
          $$FavoriteContentsTableAnnotationComposer,
          $$FavoriteContentsTableCreateCompanionBuilder,
          $$FavoriteContentsTableUpdateCompanionBuilder,
          (FavoriteContent, $$FavoriteContentsTableReferences),
          FavoriteContent,
          PrefetchHooks Function({bool contentId})
        > {
  $$FavoriteContentsTableTableManager(
    _$AppDatabase db,
    $FavoriteContentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FavoriteContentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FavoriteContentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FavoriteContentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> contentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FavoriteContentsCompanion(
                contentId: contentId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> contentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FavoriteContentsCompanion.insert(
                contentId: contentId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FavoriteContentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({contentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (contentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.contentId,
                                referencedTable:
                                    $$FavoriteContentsTableReferences
                                        ._contentIdTable(db),
                                referencedColumn:
                                    $$FavoriteContentsTableReferences
                                        ._contentIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FavoriteContentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FavoriteContentsTable,
      FavoriteContent,
      $$FavoriteContentsTableFilterComposer,
      $$FavoriteContentsTableOrderingComposer,
      $$FavoriteContentsTableAnnotationComposer,
      $$FavoriteContentsTableCreateCompanionBuilder,
      $$FavoriteContentsTableUpdateCompanionBuilder,
      (FavoriteContent, $$FavoriteContentsTableReferences),
      FavoriteContent,
      PrefetchHooks Function({bool contentId})
    >;
typedef $$FlashcardGroupsTableCreateCompanionBuilder =
    FlashcardGroupsCompanion Function({
      Value<int> id,
      required String name,
      Value<int?> categoryId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });
typedef $$FlashcardGroupsTableUpdateCompanionBuilder =
    FlashcardGroupsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int?> categoryId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$FlashcardGroupsTableReferences
    extends
        BaseReferences<_$AppDatabase, $FlashcardGroupsTable, FlashcardGroup> {
  $$FlashcardGroupsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('flashcard_groups__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $FlashcardGroupItemsTable,
    List<FlashcardGroupItem>
  >
  _flashcardGroupItemsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.flashcardGroupItems,
        aliasName: 'flashcard_groups__id__flashcard_group_items__group_id',
      );

  $$FlashcardGroupItemsTableProcessedTableManager get flashcardGroupItemsRefs {
    final manager = $$FlashcardGroupItemsTableTableManager(
      $_db,
      $_db.flashcardGroupItems,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _flashcardGroupItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FlashcardGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $FlashcardGroupsTable> {
  $$FlashcardGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> flashcardGroupItemsRefs(
    Expression<bool> Function($$FlashcardGroupItemsTableFilterComposer f) f,
  ) {
    final $$FlashcardGroupItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.flashcardGroupItems,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupItemsTableFilterComposer(
            $db: $db,
            $table: $db.flashcardGroupItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FlashcardGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $FlashcardGroupsTable> {
  $$FlashcardGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FlashcardGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlashcardGroupsTable> {
  $$FlashcardGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> flashcardGroupItemsRefs<T extends Object>(
    Expression<T> Function($$FlashcardGroupItemsTableAnnotationComposer a) f,
  ) {
    final $$FlashcardGroupItemsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.flashcardGroupItems,
          getReferencedColumn: (t) => t.groupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FlashcardGroupItemsTableAnnotationComposer(
                $db: $db,
                $table: $db.flashcardGroupItems,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FlashcardGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FlashcardGroupsTable,
          FlashcardGroup,
          $$FlashcardGroupsTableFilterComposer,
          $$FlashcardGroupsTableOrderingComposer,
          $$FlashcardGroupsTableAnnotationComposer,
          $$FlashcardGroupsTableCreateCompanionBuilder,
          $$FlashcardGroupsTableUpdateCompanionBuilder,
          (FlashcardGroup, $$FlashcardGroupsTableReferences),
          FlashcardGroup,
          PrefetchHooks Function({
            bool categoryId,
            bool flashcardGroupItemsRefs,
          })
        > {
  $$FlashcardGroupsTableTableManager(
    _$AppDatabase db,
    $FlashcardGroupsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlashcardGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlashcardGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FlashcardGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => FlashcardGroupsCompanion(
                id: id,
                name: name,
                categoryId: categoryId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> categoryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => FlashcardGroupsCompanion.insert(
                id: id,
                name: name,
                categoryId: categoryId,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FlashcardGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({categoryId = false, flashcardGroupItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (flashcardGroupItemsRefs) db.flashcardGroupItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable:
                                        $$FlashcardGroupsTableReferences
                                            ._categoryIdTable(db),
                                    referencedColumn:
                                        $$FlashcardGroupsTableReferences
                                            ._categoryIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (flashcardGroupItemsRefs)
                        await $_getPrefetchedData<
                          FlashcardGroup,
                          $FlashcardGroupsTable,
                          FlashcardGroupItem
                        >(
                          currentTable: table,
                          referencedTable: $$FlashcardGroupsTableReferences
                              ._flashcardGroupItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FlashcardGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).flashcardGroupItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.groupId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FlashcardGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FlashcardGroupsTable,
      FlashcardGroup,
      $$FlashcardGroupsTableFilterComposer,
      $$FlashcardGroupsTableOrderingComposer,
      $$FlashcardGroupsTableAnnotationComposer,
      $$FlashcardGroupsTableCreateCompanionBuilder,
      $$FlashcardGroupsTableUpdateCompanionBuilder,
      (FlashcardGroup, $$FlashcardGroupsTableReferences),
      FlashcardGroup,
      PrefetchHooks Function({bool categoryId, bool flashcardGroupItemsRefs})
    >;
typedef $$FlashcardGroupItemsTableCreateCompanionBuilder =
    FlashcardGroupItemsCompanion Function({
      Value<int> id,
      required int groupId,
      required int contentId,
      Value<DateTime> createdAt,
    });
typedef $$FlashcardGroupItemsTableUpdateCompanionBuilder =
    FlashcardGroupItemsCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<int> contentId,
      Value<DateTime> createdAt,
    });

final class $$FlashcardGroupItemsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FlashcardGroupItemsTable,
          FlashcardGroupItem
        > {
  $$FlashcardGroupItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FlashcardGroupsTable _groupIdTable(_$AppDatabase db) => db
      .flashcardGroups
      .createAlias('flashcard_group_items__group_id__flashcard_groups__id');

  $$FlashcardGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<int>('group_id')!;

    final manager = $$FlashcardGroupsTableTableManager(
      $_db,
      $_db.flashcardGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('flashcard_group_items__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FlashcardGroupItemsTableFilterComposer
    extends Composer<_$AppDatabase, $FlashcardGroupItemsTable> {
  $$FlashcardGroupItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FlashcardGroupsTableFilterComposer get groupId {
    final $$FlashcardGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.flashcardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupsTableFilterComposer(
            $db: $db,
            $table: $db.flashcardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FlashcardGroupItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $FlashcardGroupItemsTable> {
  $$FlashcardGroupItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FlashcardGroupsTableOrderingComposer get groupId {
    final $$FlashcardGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.flashcardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.flashcardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FlashcardGroupItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FlashcardGroupItemsTable> {
  $$FlashcardGroupItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$FlashcardGroupsTableAnnotationComposer get groupId {
    final $$FlashcardGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.flashcardGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FlashcardGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.flashcardGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FlashcardGroupItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FlashcardGroupItemsTable,
          FlashcardGroupItem,
          $$FlashcardGroupItemsTableFilterComposer,
          $$FlashcardGroupItemsTableOrderingComposer,
          $$FlashcardGroupItemsTableAnnotationComposer,
          $$FlashcardGroupItemsTableCreateCompanionBuilder,
          $$FlashcardGroupItemsTableUpdateCompanionBuilder,
          (FlashcardGroupItem, $$FlashcardGroupItemsTableReferences),
          FlashcardGroupItem,
          PrefetchHooks Function({bool groupId, bool contentId})
        > {
  $$FlashcardGroupItemsTableTableManager(
    _$AppDatabase db,
    $FlashcardGroupItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FlashcardGroupItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FlashcardGroupItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FlashcardGroupItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => FlashcardGroupItemsCompanion(
                id: id,
                groupId: groupId,
                contentId: contentId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required int contentId,
                Value<DateTime> createdAt = const Value.absent(),
              }) => FlashcardGroupItemsCompanion.insert(
                id: id,
                groupId: groupId,
                contentId: contentId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FlashcardGroupItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false, contentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (groupId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.groupId,
                                referencedTable:
                                    $$FlashcardGroupItemsTableReferences
                                        ._groupIdTable(db),
                                referencedColumn:
                                    $$FlashcardGroupItemsTableReferences
                                        ._groupIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (contentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.contentId,
                                referencedTable:
                                    $$FlashcardGroupItemsTableReferences
                                        ._contentIdTable(db),
                                referencedColumn:
                                    $$FlashcardGroupItemsTableReferences
                                        ._contentIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FlashcardGroupItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FlashcardGroupItemsTable,
      FlashcardGroupItem,
      $$FlashcardGroupItemsTableFilterComposer,
      $$FlashcardGroupItemsTableOrderingComposer,
      $$FlashcardGroupItemsTableAnnotationComposer,
      $$FlashcardGroupItemsTableCreateCompanionBuilder,
      $$FlashcardGroupItemsTableUpdateCompanionBuilder,
      (FlashcardGroupItem, $$FlashcardGroupItemsTableReferences),
      FlashcardGroupItem,
      PrefetchHooks Function({bool groupId, bool contentId})
    >;
typedef $$QuizAttemptsTableCreateCompanionBuilder =
    QuizAttemptsCompanion Function({
      Value<int> id,
      required int totalQuestions,
      required int correctAnswers,
      required int durationSeconds,
      Value<DateTime> completedAt,
      Value<String> status,
      Value<int> repeatCount,
    });
typedef $$QuizAttemptsTableUpdateCompanionBuilder =
    QuizAttemptsCompanion Function({
      Value<int> id,
      Value<int> totalQuestions,
      Value<int> correctAnswers,
      Value<int> durationSeconds,
      Value<DateTime> completedAt,
      Value<String> status,
      Value<int> repeatCount,
    });

final class $$QuizAttemptsTableReferences
    extends BaseReferences<_$AppDatabase, $QuizAttemptsTable, QuizAttempt> {
  $$QuizAttemptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$QuizAttemptAnswersTable, List<QuizAttemptAnswer>>
  _quizAttemptAnswersRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.quizAttemptAnswers,
        aliasName: 'quiz_attempts__id__quiz_attempt_answers__attempt_id',
      );

  $$QuizAttemptAnswersTableProcessedTableManager get quizAttemptAnswersRefs {
    final manager = $$QuizAttemptAnswersTableTableManager(
      $_db,
      $_db.quizAttemptAnswers,
    ).filter((f) => f.attemptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _quizAttemptAnswersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuizAttemptLogsTable, List<QuizAttemptLog>>
  _quizAttemptLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.quizAttemptLogs,
    aliasName: 'quiz_attempts__id__quiz_attempt_logs__attempt_id',
  );

  $$QuizAttemptLogsTableProcessedTableManager get quizAttemptLogsRefs {
    final manager = $$QuizAttemptLogsTableTableManager(
      $_db,
      $_db.quizAttemptLogs,
    ).filter((f) => f.attemptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _quizAttemptLogsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuizAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> quizAttemptAnswersRefs(
    Expression<bool> Function($$QuizAttemptAnswersTableFilterComposer f) f,
  ) {
    final $$QuizAttemptAnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.quizAttemptAnswers,
      getReferencedColumn: (t) => t.attemptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptAnswersTableFilterComposer(
            $db: $db,
            $table: $db.quizAttemptAnswers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> quizAttemptLogsRefs(
    Expression<bool> Function($$QuizAttemptLogsTableFilterComposer f) f,
  ) {
    final $$QuizAttemptLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.quizAttemptLogs,
      getReferencedColumn: (t) => t.attemptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptLogsTableFilterComposer(
            $db: $db,
            $table: $db.quizAttemptLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizAttemptsTable> {
  $$QuizAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => column,
  );

  Expression<T> quizAttemptAnswersRefs<T extends Object>(
    Expression<T> Function($$QuizAttemptAnswersTableAnnotationComposer a) f,
  ) {
    final $$QuizAttemptAnswersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.quizAttemptAnswers,
          getReferencedColumn: (t) => t.attemptId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuizAttemptAnswersTableAnnotationComposer(
                $db: $db,
                $table: $db.quizAttemptAnswers,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> quizAttemptLogsRefs<T extends Object>(
    Expression<T> Function($$QuizAttemptLogsTableAnnotationComposer a) f,
  ) {
    final $$QuizAttemptLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.quizAttemptLogs,
      getReferencedColumn: (t) => t.attemptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.quizAttemptLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizAttemptsTable,
          QuizAttempt,
          $$QuizAttemptsTableFilterComposer,
          $$QuizAttemptsTableOrderingComposer,
          $$QuizAttemptsTableAnnotationComposer,
          $$QuizAttemptsTableCreateCompanionBuilder,
          $$QuizAttemptsTableUpdateCompanionBuilder,
          (QuizAttempt, $$QuizAttemptsTableReferences),
          QuizAttempt,
          PrefetchHooks Function({
            bool quizAttemptAnswersRefs,
            bool quizAttemptLogsRefs,
          })
        > {
  $$QuizAttemptsTableTableManager(_$AppDatabase db, $QuizAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
              }) => QuizAttemptsCompanion(
                id: id,
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                completedAt: completedAt,
                status: status,
                repeatCount: repeatCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int totalQuestions,
                required int correctAnswers,
                required int durationSeconds,
                Value<DateTime> completedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
              }) => QuizAttemptsCompanion.insert(
                id: id,
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                completedAt: completedAt,
                status: status,
                repeatCount: repeatCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuizAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({quizAttemptAnswersRefs = false, quizAttemptLogsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (quizAttemptAnswersRefs) db.quizAttemptAnswers,
                    if (quizAttemptLogsRefs) db.quizAttemptLogs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (quizAttemptAnswersRefs)
                        await $_getPrefetchedData<
                          QuizAttempt,
                          $QuizAttemptsTable,
                          QuizAttemptAnswer
                        >(
                          currentTable: table,
                          referencedTable: $$QuizAttemptsTableReferences
                              ._quizAttemptAnswersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuizAttemptsTableReferences(
                                db,
                                table,
                                p0,
                              ).quizAttemptAnswersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.attemptId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (quizAttemptLogsRefs)
                        await $_getPrefetchedData<
                          QuizAttempt,
                          $QuizAttemptsTable,
                          QuizAttemptLog
                        >(
                          currentTable: table,
                          referencedTable: $$QuizAttemptsTableReferences
                              ._quizAttemptLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuizAttemptsTableReferences(
                                db,
                                table,
                                p0,
                              ).quizAttemptLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.attemptId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$QuizAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizAttemptsTable,
      QuizAttempt,
      $$QuizAttemptsTableFilterComposer,
      $$QuizAttemptsTableOrderingComposer,
      $$QuizAttemptsTableAnnotationComposer,
      $$QuizAttemptsTableCreateCompanionBuilder,
      $$QuizAttemptsTableUpdateCompanionBuilder,
      (QuizAttempt, $$QuizAttemptsTableReferences),
      QuizAttempt,
      PrefetchHooks Function({
        bool quizAttemptAnswersRefs,
        bool quizAttemptLogsRefs,
      })
    >;
typedef $$QuizAttemptAnswersTableCreateCompanionBuilder =
    QuizAttemptAnswersCompanion Function({
      Value<int> id,
      required int attemptId,
      required int questionOrder,
      required int contentId,
      Value<int?> selectedContentId,
      required int correctContentId,
      required String optionContentIds,
    });
typedef $$QuizAttemptAnswersTableUpdateCompanionBuilder =
    QuizAttemptAnswersCompanion Function({
      Value<int> id,
      Value<int> attemptId,
      Value<int> questionOrder,
      Value<int> contentId,
      Value<int?> selectedContentId,
      Value<int> correctContentId,
      Value<String> optionContentIds,
    });

final class $$QuizAttemptAnswersTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $QuizAttemptAnswersTable,
          QuizAttemptAnswer
        > {
  $$QuizAttemptAnswersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuizAttemptsTable _attemptIdTable(_$AppDatabase db) => db.quizAttempts
      .createAlias('quiz_attempt_answers__attempt_id__quiz_attempts__id');

  $$QuizAttemptsTableProcessedTableManager get attemptId {
    final $_column = $_itemColumn<int>('attempt_id')!;

    final manager = $$QuizAttemptsTableTableManager(
      $_db,
      $_db.quizAttempts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attemptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContentEntriesTable _contentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('quiz_attempt_answers__content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get contentId {
    final $_column = $_itemColumn<int>('content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContentEntriesTable _selectedContentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('quiz_attempt_answers__selected_content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager? get selectedContentId {
    final $_column = $_itemColumn<int>('selected_content_id');
    if ($_column == null) return null;
    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_selectedContentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContentEntriesTable _correctContentIdTable(_$AppDatabase db) => db
      .contentEntries
      .createAlias('quiz_attempt_answers__correct_content_id__contents__id');

  $$ContentEntriesTableProcessedTableManager get correctContentId {
    final $_column = $_itemColumn<int>('correct_content_id')!;

    final manager = $$ContentEntriesTableTableManager(
      $_db,
      $_db.contentEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_correctContentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuizAttemptAnswersTableFilterComposer
    extends Composer<_$AppDatabase, $QuizAttemptAnswersTable> {
  $$QuizAttemptAnswersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionOrder => $composableBuilder(
    column: $table.questionOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get optionContentIds => $composableBuilder(
    column: $table.optionContentIds,
    builder: (column) => ColumnFilters(column),
  );

  $$QuizAttemptsTableFilterComposer get attemptId {
    final $$QuizAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.quizAttempts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.quizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableFilterComposer get contentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableFilterComposer get selectedContentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedContentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableFilterComposer get correctContentId {
    final $$ContentEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.correctContentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableFilterComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizAttemptAnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizAttemptAnswersTable> {
  $$QuizAttemptAnswersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionOrder => $composableBuilder(
    column: $table.questionOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get optionContentIds => $composableBuilder(
    column: $table.optionContentIds,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuizAttemptsTableOrderingComposer get attemptId {
    final $$QuizAttemptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.quizAttempts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptsTableOrderingComposer(
            $db: $db,
            $table: $db.quizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableOrderingComposer get contentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableOrderingComposer get selectedContentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedContentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableOrderingComposer get correctContentId {
    final $$ContentEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.correctContentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizAttemptAnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizAttemptAnswersTable> {
  $$QuizAttemptAnswersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get questionOrder => $composableBuilder(
    column: $table.questionOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get optionContentIds => $composableBuilder(
    column: $table.optionContentIds,
    builder: (column) => column,
  );

  $$QuizAttemptsTableAnnotationComposer get attemptId {
    final $$QuizAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.quizAttempts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.quizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableAnnotationComposer get contentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.contentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableAnnotationComposer get selectedContentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.selectedContentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContentEntriesTableAnnotationComposer get correctContentId {
    final $$ContentEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.correctContentId,
      referencedTable: $db.contentEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContentEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.contentEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizAttemptAnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizAttemptAnswersTable,
          QuizAttemptAnswer,
          $$QuizAttemptAnswersTableFilterComposer,
          $$QuizAttemptAnswersTableOrderingComposer,
          $$QuizAttemptAnswersTableAnnotationComposer,
          $$QuizAttemptAnswersTableCreateCompanionBuilder,
          $$QuizAttemptAnswersTableUpdateCompanionBuilder,
          (QuizAttemptAnswer, $$QuizAttemptAnswersTableReferences),
          QuizAttemptAnswer,
          PrefetchHooks Function({
            bool attemptId,
            bool contentId,
            bool selectedContentId,
            bool correctContentId,
          })
        > {
  $$QuizAttemptAnswersTableTableManager(
    _$AppDatabase db,
    $QuizAttemptAnswersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizAttemptAnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizAttemptAnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizAttemptAnswersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> attemptId = const Value.absent(),
                Value<int> questionOrder = const Value.absent(),
                Value<int> contentId = const Value.absent(),
                Value<int?> selectedContentId = const Value.absent(),
                Value<int> correctContentId = const Value.absent(),
                Value<String> optionContentIds = const Value.absent(),
              }) => QuizAttemptAnswersCompanion(
                id: id,
                attemptId: attemptId,
                questionOrder: questionOrder,
                contentId: contentId,
                selectedContentId: selectedContentId,
                correctContentId: correctContentId,
                optionContentIds: optionContentIds,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int attemptId,
                required int questionOrder,
                required int contentId,
                Value<int?> selectedContentId = const Value.absent(),
                required int correctContentId,
                required String optionContentIds,
              }) => QuizAttemptAnswersCompanion.insert(
                id: id,
                attemptId: attemptId,
                questionOrder: questionOrder,
                contentId: contentId,
                selectedContentId: selectedContentId,
                correctContentId: correctContentId,
                optionContentIds: optionContentIds,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuizAttemptAnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                attemptId = false,
                contentId = false,
                selectedContentId = false,
                correctContentId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (attemptId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.attemptId,
                                    referencedTable:
                                        $$QuizAttemptAnswersTableReferences
                                            ._attemptIdTable(db),
                                    referencedColumn:
                                        $$QuizAttemptAnswersTableReferences
                                            ._attemptIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (contentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.contentId,
                                    referencedTable:
                                        $$QuizAttemptAnswersTableReferences
                                            ._contentIdTable(db),
                                    referencedColumn:
                                        $$QuizAttemptAnswersTableReferences
                                            ._contentIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (selectedContentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.selectedContentId,
                                    referencedTable:
                                        $$QuizAttemptAnswersTableReferences
                                            ._selectedContentIdTable(db),
                                    referencedColumn:
                                        $$QuizAttemptAnswersTableReferences
                                            ._selectedContentIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (correctContentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.correctContentId,
                                    referencedTable:
                                        $$QuizAttemptAnswersTableReferences
                                            ._correctContentIdTable(db),
                                    referencedColumn:
                                        $$QuizAttemptAnswersTableReferences
                                            ._correctContentIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$QuizAttemptAnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizAttemptAnswersTable,
      QuizAttemptAnswer,
      $$QuizAttemptAnswersTableFilterComposer,
      $$QuizAttemptAnswersTableOrderingComposer,
      $$QuizAttemptAnswersTableAnnotationComposer,
      $$QuizAttemptAnswersTableCreateCompanionBuilder,
      $$QuizAttemptAnswersTableUpdateCompanionBuilder,
      (QuizAttemptAnswer, $$QuizAttemptAnswersTableReferences),
      QuizAttemptAnswer,
      PrefetchHooks Function({
        bool attemptId,
        bool contentId,
        bool selectedContentId,
        bool correctContentId,
      })
    >;
typedef $$QuizAttemptLogsTableCreateCompanionBuilder =
    QuizAttemptLogsCompanion Function({
      Value<int> id,
      required int attemptId,
      required int attemptNumber,
      required int totalQuestions,
      required int correctAnswers,
      required int durationSeconds,
      Value<String> status,
      Value<DateTime> completedAt,
    });
typedef $$QuizAttemptLogsTableUpdateCompanionBuilder =
    QuizAttemptLogsCompanion Function({
      Value<int> id,
      Value<int> attemptId,
      Value<int> attemptNumber,
      Value<int> totalQuestions,
      Value<int> correctAnswers,
      Value<int> durationSeconds,
      Value<String> status,
      Value<DateTime> completedAt,
    });

final class $$QuizAttemptLogsTableReferences
    extends
        BaseReferences<_$AppDatabase, $QuizAttemptLogsTable, QuizAttemptLog> {
  $$QuizAttemptLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuizAttemptsTable _attemptIdTable(_$AppDatabase db) => db.quizAttempts
      .createAlias('quiz_attempt_logs__attempt_id__quiz_attempts__id');

  $$QuizAttemptsTableProcessedTableManager get attemptId {
    final $_column = $_itemColumn<int>('attempt_id')!;

    final manager = $$QuizAttemptsTableTableManager(
      $_db,
      $_db.quizAttempts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attemptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuizAttemptLogsTableFilterComposer
    extends Composer<_$AppDatabase, $QuizAttemptLogsTable> {
  $$QuizAttemptLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuizAttemptsTableFilterComposer get attemptId {
    final $$QuizAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.quizAttempts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.quizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizAttemptLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizAttemptLogsTable> {
  $$QuizAttemptLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuizAttemptsTableOrderingComposer get attemptId {
    final $$QuizAttemptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.quizAttempts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptsTableOrderingComposer(
            $db: $db,
            $table: $db.quizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizAttemptLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizAttemptLogsTable> {
  $$QuizAttemptLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get attemptNumber => $composableBuilder(
    column: $table.attemptNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalQuestions => $composableBuilder(
    column: $table.totalQuestions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctAnswers => $composableBuilder(
    column: $table.correctAnswers,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$QuizAttemptsTableAnnotationComposer get attemptId {
    final $$QuizAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.quizAttempts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuizAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.quizAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuizAttemptLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizAttemptLogsTable,
          QuizAttemptLog,
          $$QuizAttemptLogsTableFilterComposer,
          $$QuizAttemptLogsTableOrderingComposer,
          $$QuizAttemptLogsTableAnnotationComposer,
          $$QuizAttemptLogsTableCreateCompanionBuilder,
          $$QuizAttemptLogsTableUpdateCompanionBuilder,
          (QuizAttemptLog, $$QuizAttemptLogsTableReferences),
          QuizAttemptLog,
          PrefetchHooks Function({bool attemptId})
        > {
  $$QuizAttemptLogsTableTableManager(
    _$AppDatabase db,
    $QuizAttemptLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizAttemptLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizAttemptLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizAttemptLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> attemptId = const Value.absent(),
                Value<int> attemptNumber = const Value.absent(),
                Value<int> totalQuestions = const Value.absent(),
                Value<int> correctAnswers = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
              }) => QuizAttemptLogsCompanion(
                id: id,
                attemptId: attemptId,
                attemptNumber: attemptNumber,
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                status: status,
                completedAt: completedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int attemptId,
                required int attemptNumber,
                required int totalQuestions,
                required int correctAnswers,
                required int durationSeconds,
                Value<String> status = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
              }) => QuizAttemptLogsCompanion.insert(
                id: id,
                attemptId: attemptId,
                attemptNumber: attemptNumber,
                totalQuestions: totalQuestions,
                correctAnswers: correctAnswers,
                durationSeconds: durationSeconds,
                status: status,
                completedAt: completedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QuizAttemptLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({attemptId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (attemptId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.attemptId,
                                referencedTable:
                                    $$QuizAttemptLogsTableReferences
                                        ._attemptIdTable(db),
                                referencedColumn:
                                    $$QuizAttemptLogsTableReferences
                                        ._attemptIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$QuizAttemptLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizAttemptLogsTable,
      QuizAttemptLog,
      $$QuizAttemptLogsTableFilterComposer,
      $$QuizAttemptLogsTableOrderingComposer,
      $$QuizAttemptLogsTableAnnotationComposer,
      $$QuizAttemptLogsTableCreateCompanionBuilder,
      $$QuizAttemptLogsTableUpdateCompanionBuilder,
      (QuizAttemptLog, $$QuizAttemptLogsTableReferences),
      QuizAttemptLog,
      PrefetchHooks Function({bool attemptId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LanguagesTableTableManager get languages =>
      $$LanguagesTableTableManager(_db, _db.languages);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$CategoryTranslationsTableTableManager get categoryTranslations =>
      $$CategoryTranslationsTableTableManager(_db, _db.categoryTranslations);
  $$ContentEntriesTableTableManager get contentEntries =>
      $$ContentEntriesTableTableManager(_db, _db.contentEntries);
  $$ContentTranslationsTableTableManager get contentTranslations =>
      $$ContentTranslationsTableTableManager(_db, _db.contentTranslations);
  $$ContentVariantsTableTableManager get contentVariants =>
      $$ContentVariantsTableTableManager(_db, _db.contentVariants);
  $$DefinitionsTableTableManager get definitions =>
      $$DefinitionsTableTableManager(_db, _db.definitions);
  $$DefinitionTranslationsTableTableManager get definitionTranslations =>
      $$DefinitionTranslationsTableTableManager(
        _db,
        _db.definitionTranslations,
      );
  $$ExamplesTableTableManager get examples =>
      $$ExamplesTableTableManager(_db, _db.examples);
  $$ExampleTranslationsTableTableManager get exampleTranslations =>
      $$ExampleTranslationsTableTableManager(_db, _db.exampleTranslations);
  $$ContentCategoriesTableTableManager get contentCategories =>
      $$ContentCategoriesTableTableManager(_db, _db.contentCategories);
  $$FavoriteContentsTableTableManager get favoriteContents =>
      $$FavoriteContentsTableTableManager(_db, _db.favoriteContents);
  $$FlashcardGroupsTableTableManager get flashcardGroups =>
      $$FlashcardGroupsTableTableManager(_db, _db.flashcardGroups);
  $$FlashcardGroupItemsTableTableManager get flashcardGroupItems =>
      $$FlashcardGroupItemsTableTableManager(_db, _db.flashcardGroupItems);
  $$QuizAttemptsTableTableManager get quizAttempts =>
      $$QuizAttemptsTableTableManager(_db, _db.quizAttempts);
  $$QuizAttemptAnswersTableTableManager get quizAttemptAnswers =>
      $$QuizAttemptAnswersTableTableManager(_db, _db.quizAttemptAnswers);
  $$QuizAttemptLogsTableTableManager get quizAttemptLogs =>
      $$QuizAttemptLogsTableTableManager(_db, _db.quizAttemptLogs);
}
