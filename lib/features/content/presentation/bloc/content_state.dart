import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

enum ContentStatus { initial, loading, loaded, error }

class ContentState extends Equatable {
  final ContentStatus status;
  final List<ContentEntity> contents;
  final List<CategoryEntity> categories;
  final String query;
  final int? selectedCategoryId;
  final ContentType? selectedType;
  final ContentRegion? selectedRegion;
  final ContentSortOption sortOption;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isApplyingFilter;
  final String? errorMessage;

  const ContentState({
    this.status = ContentStatus.initial,
    this.contents = const [],
    this.categories = const [],
    this.query = '',
    this.selectedCategoryId,
    this.selectedType,
    this.selectedRegion,
    this.sortOption = ContentSortOption.mostPopular,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isApplyingFilter = false,
    this.errorMessage,
  });

  int get activeFilterCount =>
      (selectedCategoryId != null ? 1 : 0) +
      (selectedType != null ? 1 : 0) +
      (selectedRegion != null ? 1 : 0);

  bool get hasActiveFilters => query.trim().isNotEmpty || activeFilterCount > 0;

  static const Object _unset = Object();

  ContentState copyWith({
    ContentStatus? status,
    List<ContentEntity>? contents,
    List<CategoryEntity>? categories,
    String? query,
    Object? selectedCategoryId = _unset,
    Object? selectedType = _unset,
    Object? selectedRegion = _unset,
    ContentSortOption? sortOption,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isApplyingFilter,
    Object? errorMessage = _unset,
  }) {
    return ContentState(
      status: status ?? this.status,
      contents: contents ?? this.contents,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      selectedCategoryId: selectedCategoryId == _unset
          ? this.selectedCategoryId
          : selectedCategoryId as int?,
      selectedType: selectedType == _unset
          ? this.selectedType
          : selectedType as ContentType?,
      selectedRegion: selectedRegion == _unset
          ? this.selectedRegion
          : selectedRegion as ContentRegion?,
      sortOption: sortOption ?? this.sortOption,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isApplyingFilter: isApplyingFilter ?? this.isApplyingFilter,
      errorMessage: errorMessage == _unset
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    contents,
    categories,
    query,
    selectedCategoryId,
    selectedType,
    selectedRegion,
    sortOption,
    hasMore,
    isLoadingMore,
    isApplyingFilter,
    errorMessage,
  ];
}
