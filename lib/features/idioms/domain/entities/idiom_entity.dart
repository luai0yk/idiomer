import 'package:equatable/equatable.dart';

class IdiomEntity extends Equatable {
  final int id;
  final String englishText;
  final String arabicText;
  final String? englishExample;
  final String? arabicExample;
  final bool isFavorite;

  const IdiomEntity({
    required this.id,
    required this.englishText,
    required this.arabicText,
    this.englishExample,
    this.arabicExample,
    this.isFavorite = false,
  });

  @override
  List<Object?> get props => [
    id,
    englishText,
    arabicText,
    englishExample,
    arabicExample,
    isFavorite,
  ];
}
