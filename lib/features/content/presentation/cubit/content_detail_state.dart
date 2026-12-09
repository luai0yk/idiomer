import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';

enum ContentDetailStatus { initial, loading, loaded, notFound, error }

class ContentDetailState extends Equatable {
  final ContentDetailStatus status;
  final ContentDetailEntity? content;
  final List<FlashcardGroupEntity> flashcardGroups;
  final List<FlashcardGroupEntity> allFlashcardGroups;
  final List<CategoryEntity> categories;
  final String? errorMessage;

  const ContentDetailState({
    this.status = ContentDetailStatus.initial,
    this.content,
    this.flashcardGroups = const [],
    this.allFlashcardGroups = const [],
    this.categories = const [],
    this.errorMessage,
  });

  bool get isInFlashcards => flashcardGroups.isNotEmpty;

  ContentDetailState copyWith({
    ContentDetailStatus? status,
    ContentDetailEntity? content,
    List<FlashcardGroupEntity>? flashcardGroups,
    List<FlashcardGroupEntity>? allFlashcardGroups,
    List<CategoryEntity>? categories,
    String? errorMessage,
  }) {
    return ContentDetailState(
      status: status ?? this.status,
      content: content ?? this.content,
      flashcardGroups: flashcardGroups ?? this.flashcardGroups,
      allFlashcardGroups: allFlashcardGroups ?? this.allFlashcardGroups,
      categories: categories ?? this.categories,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    content,
    flashcardGroups,
    allFlashcardGroups,
    categories,
    errorMessage,
  ];
}
