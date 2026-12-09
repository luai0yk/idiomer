import 'package:equatable/equatable.dart';

class FlashcardGroupEntity extends Equatable {
  final int id;
  final String name;
  final int? categoryId;
  final int contentCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FlashcardGroupEntity({
    required this.id,
    required this.name,
    this.categoryId,
    required this.contentCount,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    categoryId,
    contentCount,
    createdAt,
    updatedAt,
  ];
}
