import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_contents_usecase.dart';
import 'package:stream_transform/stream_transform.dart';

import 'content_event.dart';
import 'content_state.dart';

EventTransformer<E> _debounce<E>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

class ContentBloc extends Bloc<ContentEvent, ContentState> {
  static const int pageSize = 50;

  final WatchContentsUseCase _watchContents;
  final WatchCategoriesUseCase _watchCategories;
  final ToggleFavoriteUseCase _toggleFavorite;
  final bool _favoritesOnly;

  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  StreamSubscription<List<ContentEntity>>? _contentsSub;
  int _currentLimit = pageSize;
  bool _hasInitialCategories = false;
  bool _hasInitialContents = false;
  Completer<void>? _initialLoadCompleter;

  ContentBloc({
    required WatchContentsUseCase watchContents,
    required WatchCategoriesUseCase watchCategories,
    required ToggleFavoriteUseCase toggleFavorite,
    bool favoritesOnly = false,
  }) : _watchContents = watchContents,
       _watchCategories = watchCategories,
       _toggleFavorite = toggleFavorite,
       _favoritesOnly = favoritesOnly,
       super(const ContentState()) {
    on<ContentStarted>(_onStarted);
    on<ContentSearchChanged>(
      _onSearchChanged,
      transformer: _debounce(const Duration(milliseconds: 250)),
    );
    on<ContentCategorySelected>(_onCategorySelected);
    on<ContentTypeSelected>(_onTypeSelected);
    on<ContentRegionSelected>(_onRegionSelected);
    on<ContentFiltersApplied>(_onFiltersApplied);
    on<ContentSortChanged>(_onSortChanged);
    on<ContentLoadMoreRequested>(_onLoadMoreRequested);
    on<ContentFavoriteToggled>(_onFavoriteToggled);
    on<ContentRetryRequested>(_onRetryRequested);
    on<ContentFiltersCleared>(_onFiltersCleared);
    on<ContentCategoriesUpdated>(_onCategoriesUpdated);
    on<ContentListUpdated>(_onListUpdated);
    on<ContentStreamFailed>(_onStreamFailed);
  }

  Future<void> _onStarted(
    ContentStarted event,
    Emitter<ContentState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ContentStatus.loading,
        selectedCategoryId: event.categoryId,
        selectedType: event.type,
        selectedRegion: event.region,
        errorMessage: null,
      ),
    );
    _subscribeCategories();
    await _subscribeContents();
  }

  Future<void> _onSearchChanged(
    ContentSearchChanged event,
    Emitter<ContentState> emit,
  ) async {
    if (event.query == state.query) return;
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        query: event.query,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  Future<void> _onCategorySelected(
    ContentCategorySelected event,
    Emitter<ContentState> emit,
  ) async {
    final nextCategory =
        (event.toggle && state.selectedCategoryId == event.categoryId)
        ? null
        : event.categoryId;
    if (nextCategory == state.selectedCategoryId && event.categoryId != null) {
      return;
    }
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        selectedCategoryId: nextCategory,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  Future<void> _onTypeSelected(
    ContentTypeSelected event,
    Emitter<ContentState> emit,
  ) async {
    if (event.type == state.selectedType) return;
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        selectedType: event.type,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  Future<void> _onRegionSelected(
    ContentRegionSelected event,
    Emitter<ContentState> emit,
  ) async {
    if (event.region == state.selectedRegion) return;
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        selectedRegion: event.region,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  Future<void> _onFiltersApplied(
    ContentFiltersApplied event,
    Emitter<ContentState> emit,
  ) async {
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        selectedCategoryId: event.categoryId,
        selectedType: event.type,
        selectedRegion: event.region,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  Future<void> _onSortChanged(
    ContentSortChanged event,
    Emitter<ContentState> emit,
  ) async {
    if (event.sortOption == state.sortOption) return;
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        sortOption: event.sortOption,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  Future<void> _onLoadMoreRequested(
    ContentLoadMoreRequested event,
    Emitter<ContentState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;
    _currentLimit += pageSize;
    emit(state.copyWith(isLoadingMore: true));
    await _subscribeContents();
  }

  Future<void> _onFavoriteToggled(
    ContentFavoriteToggled event,
    Emitter<ContentState> emit,
  ) async {
    try {
      await _toggleFavorite(event.contentId);
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: e.toString()));
      }
    }
  }

  Future<void> _onRetryRequested(
    ContentRetryRequested event,
    Emitter<ContentState> emit,
  ) async {
    emit(state.copyWith(status: ContentStatus.loading, errorMessage: null));
    _subscribeCategories();
    await _subscribeContents();
  }

  Future<void> _onFiltersCleared(
    ContentFiltersCleared event,
    Emitter<ContentState> emit,
  ) async {
    _currentLimit = pageSize;
    emit(
      state.copyWith(
        query: '',
        selectedCategoryId: null,
        selectedType: null,
        selectedRegion: null,
        isLoadingMore: false,
        isApplyingFilter: true,
        errorMessage: null,
      ),
    );
    await _subscribeContents();
  }

  /// Starts loading if needed and completes once both categories and contents
  /// have emitted their initial snapshot (or failed).
  Future<void> ensureLoaded() async {
    if (isClosed) return;
    if (_hasInitialCategories && _hasInitialContents) return;
    if (state.status == ContentStatus.error) return;

    _initialLoadCompleter ??= Completer<void>();
    if (state.status == ContentStatus.initial) {
      add(const ContentStarted());
    }
    await _initialLoadCompleter!.future;
  }

  void _maybeCompleteInitialLoad() {
    if (_hasInitialCategories &&
        _hasInitialContents &&
        _initialLoadCompleter != null &&
        !_initialLoadCompleter!.isCompleted) {
      _initialLoadCompleter!.complete();
    }
  }

  void _onCategoriesUpdated(
    ContentCategoriesUpdated event,
    Emitter<ContentState> emit,
  ) {
    _hasInitialCategories = true;
    emit(state.copyWith(categories: event.categories));
    _maybeCompleteInitialLoad();
  }

  void _onListUpdated(ContentListUpdated event, Emitter<ContentState> emit) {
    final hasMore = event.contents.length > _currentLimit;
    final visibleContents = hasMore
        ? event.contents.take(_currentLimit).toList()
        : event.contents;

    _hasInitialContents = true;
    emit(
      state.copyWith(
        status: ContentStatus.loaded,
        contents: visibleContents,
        hasMore: hasMore,
        isLoadingMore: false,
        isApplyingFilter: false,
        errorMessage: null,
      ),
    );
    _maybeCompleteInitialLoad();
  }

  void _onStreamFailed(ContentStreamFailed event, Emitter<ContentState> emit) {
    emit(
      state.copyWith(
        status: ContentStatus.error,
        isLoadingMore: false,
        isApplyingFilter: false,
        errorMessage: event.message,
      ),
    );
    if (_initialLoadCompleter != null && !_initialLoadCompleter!.isCompleted) {
      _initialLoadCompleter!.complete();
    }
  }

  void _subscribeCategories() {
    _categoriesSub?.cancel();
    _categoriesSub = _watchCategories().listen(
      (categories) {
        if (!isClosed) add(ContentCategoriesUpdated(categories));
      },
      onError: (Object error) {
        if (!isClosed) add(ContentStreamFailed(error.toString()));
      },
    );
  }

  Future<void> _subscribeContents() async {
    await _contentsSub?.cancel();
    if (isClosed) return;

    // Fetch one extra item to determine whether more pages are available.
    _contentsSub =
        _watchContents(
          query: state.query,
          categoryId: state.selectedCategoryId,
          type: state.selectedType,
          region: state.selectedRegion,
          limit: _currentLimit + 1,
          favoritesOnly: _favoritesOnly,
          sortOption: state.sortOption,
        ).listen(
          (contents) {
            if (!isClosed) add(ContentListUpdated(contents));
          },
          onError: (Object error) {
            if (!isClosed) add(ContentStreamFailed(error.toString()));
          },
        );
  }

  @override
  Future<void> close() async {
    if (_initialLoadCompleter != null && !_initialLoadCompleter!.isCompleted) {
      _initialLoadCompleter!.complete();
    }
    await _categoriesSub?.cancel();
    await _contentsSub?.cancel();
    return super.close();
  }
}
