import 'package:equatable/equatable.dart';

class QuizAnswerSubmission extends Equatable {
  final int contentId;
  final int? selectedContentId;
  final int correctContentId;
  final List<int> optionContentIds;

  const QuizAnswerSubmission({
    required this.contentId,
    required this.selectedContentId,
    required this.correctContentId,
    required this.optionContentIds,
  });

  @override
  List<Object?> get props => [
    contentId,
    selectedContentId,
    correctContentId,
    optionContentIds,
  ];
}
