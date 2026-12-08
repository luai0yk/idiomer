import 'package:equatable/equatable.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';

enum IdiomsStatus { initial, loading, loaded, error }

class IdiomsState extends Equatable {
  final IdiomsStatus status;
  final List<IdiomEntity> idioms;
  final List<CategoryEntity> categories;
  final String query;
  final int? selectedCategoryId;
  final IdiomType? selectedType;
  final IdiomRegion? selectedRegion;
  final IdiomSortOption sortOption;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isApplyingFilter;
  final String? errorMessage;

  const IdiomsState({
    this.status = IdiomsStatus.initial,
    this.idioms = const [],
    this.categories = const [],
    this.query = '',
    this.selectedCategoryId,
    this.selectedType,
    this.selectedRegion,
    this.sortOption = IdiomSortOption.mostPopular,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isApplyingFilter = false,
    this.errorMessage,
  });

  int get activeFilterCount =>
      (selectedCategoryId != null ? 1 : 0) +
      (selectedType != null ? 1 : 0) +
      (selectedRegion != null ? 1 : 0);

  bool get hasActiveFilters =>
      query.trim().isNotEmpty || activeFilterCount > 0;

  static const Object _unset = Object();

  IdiomsState copyWith({
    IdiomsStatus? status,
    List<IdiomEntity>? idioms,
    List<CategoryEntity>? categories,
    String? query,
    Object? selectedCategoryId = _unset,
    Object? selectedType = _unset,
    Object? selectedRegion = _unset,
    IdiomSortOption? sortOption,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isApplyingFilter,
    Object? errorMessage = _unset,
  }) {
    return IdiomsState(
      status: status ?? this.status,
      idioms: idioms ?? this.idioms,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      selectedCategoryId: selectedCategoryId == _unset
          ? this.selectedCategoryId
          : selectedCategoryId as int?,
      selectedType: selectedType == _unset
          ? this.selectedType
          : selectedType as IdiomType?,
      selectedRegion: selectedRegion == _unset
          ? this.selectedRegion
          : selectedRegion as IdiomRegion?,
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
    idioms,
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
