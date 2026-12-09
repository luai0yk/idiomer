import 'package:equatable/equatable.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';

class IdiomEntity extends Equatable {
  final int id;
  final String englishText;
  final String arabicText;
  final String? englishExample;
  final String? arabicExample;
  final IdiomType type;
  final IdiomRegion region;
  final bool isFavorite;
  final bool isInFlashcards;

  const IdiomEntity({
    required this.id,
    required this.englishText,
    required this.arabicText,
    this.englishExample,
    this.arabicExample,
    this.type = IdiomType.idiom,
    this.region = IdiomRegion.both,
    this.isFavorite = false,
    this.isInFlashcards = false,
  });

  @override
  List<Object?> get props => [
    id,
    englishText,
    arabicText,
    englishExample,
    arabicExample,
    type,
    region,
    isFavorite,
    isInFlashcards,
  ];
}
