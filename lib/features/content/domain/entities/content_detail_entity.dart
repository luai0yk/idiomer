import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

class ContentVariantEntity extends Equatable {
  final int id;
  final String variantText;
  final ContentRegion? region;

  const ContentVariantEntity({
    required this.id,
    required this.variantText,
    this.region,
  });

  @override
  List<Object?> get props => [id, variantText, region];
}

class ContentDefinitionEntity extends Equatable {
  final int id;
  final int displayOrder;
  final String englishMeaning;
  final String arabicMeaning;

  const ContentDefinitionEntity({
    required this.id,
    required this.displayOrder,
    required this.englishMeaning,
    required this.arabicMeaning,
  });

  @override
  List<Object?> get props => [id, displayOrder, englishMeaning, arabicMeaning];
}

class ContentExampleEntity extends Equatable {
  final int id;
  final int? definitionId;
  final int displayOrder;
  final String englishSentence;
  final String arabicSentence;

  const ContentExampleEntity({
    required this.id,
    this.definitionId,
    required this.displayOrder,
    required this.englishSentence,
    required this.arabicSentence,
  });

  @override
  List<Object?> get props => [
    id,
    definitionId,
    displayOrder,
    englishSentence,
    arabicSentence,
  ];
}

class ContentDetailEntity extends Equatable {
  final int id;
  final String englishText;
  final String arabicText;
  final String? englishNotes;
  final String? arabicNotes;
  final ContentType type;
  final ContentRegion region;
  final List<ContentVariantEntity> variants;
  final List<ContentDefinitionEntity> definitions;
  final List<ContentExampleEntity> examples;
  final List<CategoryEntity> categories;
  final bool isFavorite;

  const ContentDetailEntity({
    required this.id,
    required this.englishText,
    required this.arabicText,
    this.englishNotes,
    this.arabicNotes,
    this.type = ContentType.idiom,
    this.region = ContentRegion.both,
    this.variants = const [],
    required this.definitions,
    required this.examples,
    required this.categories,
    required this.isFavorite,
  });

  @override
  List<Object?> get props => [
    id,
    englishText,
    arabicText,
    englishNotes,
    arabicNotes,
    type,
    region,
    variants,
    definitions,
    examples,
    categories,
    isFavorite,
  ];
}
