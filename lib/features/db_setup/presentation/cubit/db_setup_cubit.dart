import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/domain/usecases/initialize_database_usecase.dart';

import 'db_setup_state.dart';

class DbSetupCubit extends Cubit<DbSetupState> {
  final InitializeDatabaseUseCase _initializeDatabase;
  final Future<void> Function()? _onReady;
  StreamSubscription<DbSetupProgress>? _subscription;

  DbSetupCubit({
    required InitializeDatabaseUseCase initializeDatabase,
    Future<void> Function()? onReady,
  }) : _initializeDatabase = initializeDatabase,
       _onReady = onReady,
       super(const DbSetupState());

  Future<void> startSetup() async {
    await _subscription?.cancel();
    if (isClosed) return;
    emit(const DbSetupState(stage: DbSetupStage.checking));

    _subscription = _initializeDatabase().listen(
      (progress) async {
        if (progress.stage == DbSetupStage.ready && _onReady != null) {
          try {
            await _onReady();
          } catch (_) {
            // Fall back to lazy loading in the tabs if preload fails.
          }
        }
        if (!isClosed) {
          emit(DbSetupState.fromProgress(progress));
        }
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            DbSetupState(
              stage: DbSetupStage.error,
              errorType: DbSetupErrorType.unknown,
              errorDetail: error.toString(),
            ),
          );
        }
      },
    );
  }

  void retry() {
    startSetup();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
