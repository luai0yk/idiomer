import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

class ContentEntity extends Equatable {
  final int id;
  final String englishText;
  final String arabicText;
  final String? englishExample;
  final String? arabicExample;
  final ContentType type;
  final ContentRegion region;
  final bool isFavorite;
  final bool isInFlashcards;

  const ContentEntity({
    required this.id,
    required this.englishText,
    required this.arabicText,
    this.englishExample,
    this.arabicExample,
    this.type = ContentType.idiom,
    this.region = ContentRegion.both,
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
