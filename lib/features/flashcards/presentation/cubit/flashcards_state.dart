import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';

enum FlashcardsStatus { initial, loading, loaded, error }

class FlashcardsState extends Equatable {
  final FlashcardsStatus status;
  final List<FlashcardGroupEntity> groups;
  final List<CategoryEntity> categories;
  final String? errorMessage;

  const FlashcardsState({
    this.status = FlashcardsStatus.initial,
    this.groups = const [],
    this.categories = const [],
    this.errorMessage,
  });

  static const Object _unset = Object();

  FlashcardsState copyWith({
    FlashcardsStatus? status,
    List<FlashcardGroupEntity>? groups,
    List<CategoryEntity>? categories,
    Object? errorMessage = _unset,
  }) {
    return FlashcardsState(
      status: status ?? this.status,
      groups: groups ?? this.groups,
      categories: categories ?? this.categories,
      errorMessage: errorMessage == _unset
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  List<Object?> get props => [status, groups, categories, errorMessage];
}
