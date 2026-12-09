import 'package:equatable/equatable.dart';

class QuizOptionEntity extends Equatable {
  final int contentId;
  final String englishText;
  final String englishMeaning;
  final String arabicText;
  final String arabicMeaning;

  const QuizOptionEntity({
    required this.contentId,
    required this.englishText,
    required this.englishMeaning,
    required this.arabicText,
    required this.arabicMeaning,
  });

  @override
  List<Object?> get props => [
    contentId,
    englishText,
    englishMeaning,
    arabicText,
    arabicMeaning,
  ];
}

class QuizQuestionEntity extends Equatable {
  final int contentId;
  final String englishText;
  final String englishMeaning;
  final String arabicText;
  final List<QuizOptionEntity> options;
  final int correctContentId;

  const QuizQuestionEntity({
    required this.contentId,
    required this.englishText,
    required this.englishMeaning,
    required this.arabicText,
    required this.options,
    required this.correctContentId,
  });

  @override
  List<Object?> get props => [
    contentId,
    englishText,
    englishMeaning,
    arabicText,
    options,
    correctContentId,
  ];
}
