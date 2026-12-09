import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

abstract class ContentEvent extends Equatable {
  const ContentEvent();

  @override
  List<Object?> get props => [];
}

final class ContentStarted extends ContentEvent {
  final int? categoryId;
  final ContentType? type;
  final ContentRegion? region;

  const ContentStarted({this.categoryId, this.type, this.region});

  @override
  List<Object?> get props => [categoryId, type, region];
}

final class ContentSearchChanged extends ContentEvent {
  final String query;

  const ContentSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

final class ContentCategorySelected extends ContentEvent {
  final int? categoryId;
  final bool toggle;

  const ContentCategorySelected(this.categoryId, {this.toggle = true});

  @override
  List<Object?> get props => [categoryId, toggle];
}

final class ContentTypeSelected extends ContentEvent {
  final ContentType? type;

  const ContentTypeSelected(this.type);

  @override
  List<Object?> get props => [type];
}

final class ContentRegionSelected extends ContentEvent {
  final ContentRegion? region;

  const ContentRegionSelected(this.region);

  @override
  List<Object?> get props => [region];
}

final class ContentFiltersApplied extends ContentEvent {
  final int? categoryId;
  final ContentType? type;
  final ContentRegion? region;

  const ContentFiltersApplied({this.categoryId, this.type, this.region});

  @override
  List<Object?> get props => [categoryId, type, region];
}

final class ContentSortChanged extends ContentEvent {
  final ContentSortOption sortOption;

  const ContentSortChanged(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

final class ContentLoadMoreRequested extends ContentEvent {
  const ContentLoadMoreRequested();
}

final class ContentFavoriteToggled extends ContentEvent {
  final int contentId;

  const ContentFavoriteToggled(this.contentId);

  @override
  List<Object?> get props => [contentId];
}

final class ContentRetryRequested extends ContentEvent {
  const ContentRetryRequested();
}

final class ContentFiltersCleared extends ContentEvent {
  const ContentFiltersCleared();
}

final class ContentCategoriesUpdated extends ContentEvent {
  final List<CategoryEntity> categories;

  const ContentCategoriesUpdated(this.categories);

  @override
  List<Object?> get props => [categories];
}

final class ContentListUpdated extends ContentEvent {
  final List<ContentEntity> contents;

  const ContentListUpdated(this.contents);

  @override
  List<Object?> get props => [contents];
}

final class ContentStreamFailed extends ContentEvent {
  final String message;

  const ContentStreamFailed(this.message);

  @override
  List<Object?> get props => [message];
}
