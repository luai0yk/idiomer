import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/usecases/clear_all_favorites_usecase.dart';
import 'package:idiomer/features/content/presentation/bloc/content_bloc.dart';
import 'package:idiomer/features/content/presentation/bloc/content_event.dart';
import 'package:idiomer/features/content/presentation/bloc/content_state.dart';

final class FavoritesClearedRequested extends ContentEvent {
  const FavoritesClearedRequested();
}

class FavoritesBloc extends ContentBloc {
  final ClearAllFavoritesUseCase _clearAllFavorites;

  FavoritesBloc({
    required super.watchContents,
    required super.watchCategories,
    required super.toggleFavorite,
    required ClearAllFavoritesUseCase clearAllFavorites,
  }) : _clearAllFavorites = clearAllFavorites,
       super(favoritesOnly: true) {
    on<FavoritesClearedRequested>(_onClearAllFavorites);
  }

  Future<void> _onClearAllFavorites(
    FavoritesClearedRequested event,
    Emitter<ContentState> emit,
  ) async {
    try {
      await _clearAllFavorites();
    } catch (e) {
      if (!isClosed) {
        emit(state.copyWith(errorMessage: e.toString()));
      }
    }
  }
}
