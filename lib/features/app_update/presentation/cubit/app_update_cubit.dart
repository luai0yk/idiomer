import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/features/app_update/domain/usecases/check_for_update_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/get_auto_update_dialog_suppressed_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/get_installed_version_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/set_auto_update_dialog_suppressed_usecase.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_state.dart';

class AppUpdateCubit extends Cubit<AppUpdateState> {
  final CheckForUpdateUseCase _checkForUpdate;
  final GetInstalledVersionUseCase _getInstalledVersion;
  final GetAutoUpdateDialogSuppressedUseCase _getAutoDialogSuppressed;
  final SetAutoUpdateDialogSuppressedUseCase _setAutoDialogSuppressed;
  final Duration _checkInterval;
  final DateTime Function() _now;

  Timer? _periodicTimer;
  Future<void>? _inFlightAutomaticCheck;
  Future<void>? _inFlightManualCheck;
  DateTime? _lastAutomaticCheckAt;

  AppUpdateCubit({
    required CheckForUpdateUseCase checkForUpdate,
    required GetInstalledVersionUseCase getInstalledVersion,
    required GetAutoUpdateDialogSuppressedUseCase getAutoDialogSuppressed,
    required SetAutoUpdateDialogSuppressedUseCase setAutoDialogSuppressed,
    Duration checkInterval = AppConstants.updateCheckInterval,
    DateTime Function()? now,
  }) : _checkForUpdate = checkForUpdate,
       _getInstalledVersion = getInstalledVersion,
       _getAutoDialogSuppressed = getAutoDialogSuppressed,
       _setAutoDialogSuppressed = setAutoDialogSuppressed,
       _checkInterval = checkInterval,
       _now = now ?? DateTime.now,
       super(
         AppUpdateState(isAutoDialogSuppressed: getAutoDialogSuppressed()),
       );

  /// Loads the installed app version if not already populated.
  Future<void> loadInstalledVersion() async {
    if (state.installedVersion != null) return;
    final result = await _getInstalledVersion();
    if (isClosed) return;
    result.when(
      success: (version) {
        emit(state.copyWith(installedVersion: version.formatted));
      },
      failure: (_) {},
    );
  }

  /// Starts app-launch and periodic background update observation.
  void startPeriodicChecks() {
    if (_periodicTimer != null) return;
    _periodicTimer = Timer.periodic(_checkInterval, (_) {
      unawaited(checkAutomatically());
    });
    unawaited(checkAutomatically());
  }

  /// Re-checks when the app returns to foreground if the interval has elapsed.
  void onAppResumed() {
    final lastCheck = _lastAutomaticCheckAt;
    if (lastCheck == null || _now().difference(lastCheck) >= _checkInterval) {
      unawaited(checkAutomatically());
    }
  }

  /// Performs an automatic background check.
  ///
  /// Always checks GitHub Releases even when automatic dialogs are suppressed,
  /// only suppressing [AppUpdateState.autoPromptSignal] when opted out.
  Future<void> checkAutomatically() {
    if (_inFlightAutomaticCheck != null) return _inFlightAutomaticCheck!;
    if (_inFlightManualCheck != null) return _inFlightManualCheck!;

    final future = _performAutomaticCheck();
    _inFlightAutomaticCheck = future;
    return future.whenComplete(() {
      if (identical(_inFlightAutomaticCheck, future)) {
        _inFlightAutomaticCheck = null;
      }
    });
  }

  Future<void> _performAutomaticCheck() async {
    _lastAutomaticCheckAt = _now();
    final result = await _checkForUpdate();
    if (isClosed) return;

    final suppressed = _getAutoDialogSuppressed();
    result.when(
      success: (checkResult) {
        final hasUpdate = checkResult.isUpdateAvailable;
        emit(
          state.copyWith(
            status: hasUpdate
                ? AppUpdateStatus.updateAvailable
                : AppUpdateStatus.upToDate,
            installedVersion: checkResult.currentVersion.formatted,
            checkResult: checkResult,
            failureType: null,
            isAutoDialogSuppressed: suppressed,
            autoPromptSignal: hasUpdate && !suppressed
                ? state.autoPromptSignal + 1
                : state.autoPromptSignal,
          ),
        );
      },
      failure: (_) {
        // Automatic background failures stay silent and do not overwrite prior
        // known status or trigger dialogs.
      },
    );
  }

  /// Performs a user-initiated manual update check from the About page.
  ///
  /// Always executes and updates UI status regardless of [isAutoDialogSuppressed].
  Future<void> checkManually() {
    if (_inFlightManualCheck != null) return _inFlightManualCheck!;

    final future = _performManualCheck();
    _inFlightManualCheck = future;
    return future.whenComplete(() {
      if (identical(_inFlightManualCheck, future)) {
        _inFlightManualCheck = null;
      }
    });
  }

  Future<void> _performManualCheck() async {
    emit(state.copyWith(status: AppUpdateStatus.checking, failureType: null));

    final result = await _checkForUpdate();
    if (isClosed) return;

    result.when(
      success: (checkResult) {
        emit(
          state.copyWith(
            status: checkResult.isUpdateAvailable
                ? AppUpdateStatus.updateAvailable
                : AppUpdateStatus.upToDate,
            installedVersion: checkResult.currentVersion.formatted,
            checkResult: checkResult,
            failureType: null,
          ),
        );
      },
      failure: (failure) {
        emit(
          state.copyWith(
            status: AppUpdateStatus.failure,
            failureType: failure.type,
          ),
        );
      },
    );
  }

  /// Persists whether automatic update dialogs should be suppressed.
  Future<void> setAutoDialogSuppressed(bool suppressed) async {
    await _setAutoDialogSuppressed(suppressed);
    if (isClosed) return;
    emit(state.copyWith(isAutoDialogSuppressed: suppressed));
  }

  @override
  Future<void> close() {
    _periodicTimer?.cancel();
    _periodicTimer = null;
    return super.close();
  }
}
