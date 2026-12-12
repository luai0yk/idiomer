import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/features/app_update/domain/entities/app_release_info.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_check_result.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';
import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:idiomer/features/app_update/domain/usecases/check_for_update_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/get_auto_update_dialog_suppressed_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/get_installed_version_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/set_auto_update_dialog_suppressed_usecase.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_cubit.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_state.dart';

class _FakeAppUpdateRepository implements AppUpdateRepository {
  AppUpdateResult<AppUpdateCheckResult> nextCheckResult;
  AppUpdateResult<SemanticVersion> installedVersionResult;
  bool suppressed;
  int checkCallCount = 0;

  _FakeAppUpdateRepository({
    required this.nextCheckResult,
    this.installedVersionResult = const AppUpdateSuccess(
      SemanticVersion(major: 1, minor: 0, patch: 7),
    ),
    this.suppressed = false,
  });

  @override
  Future<AppUpdateResult<AppUpdateCheckResult>> checkForUpdate() async {
    checkCallCount++;
    return nextCheckResult;
  }

  @override
  Future<AppUpdateResult<SemanticVersion>> getInstalledVersion() async =>
      installedVersionResult;

  @override
  bool isAutoUpdateDialogSuppressed() => suppressed;

  @override
  Future<void> setAutoUpdateDialogSuppressed(bool value) async {
    suppressed = value;
  }
}

AppUpdateCheckResult _outdatedResult() {
  return AppUpdateCheckResult(
    currentVersion: const SemanticVersion(major: 1, minor: 0, patch: 7),
    latestRelease: const AppReleaseInfo(
      tagName: 'v1.1.0',
      version: SemanticVersion(major: 1, minor: 1, patch: 0),
      releaseNotes: 'New features',
    ),
    checkedAt: DateTime(2026, 12, 12),
  );
}

AppUpdateCheckResult _upToDateResult() {
  return AppUpdateCheckResult(
    currentVersion: const SemanticVersion(major: 1, minor: 1, patch: 0),
    latestRelease: const AppReleaseInfo(
      tagName: 'v1.1.0',
      version: SemanticVersion(major: 1, minor: 1, patch: 0),
      releaseNotes: 'Current release',
    ),
    checkedAt: DateTime(2026, 12, 12),
  );
}

AppUpdateCubit _buildCubit(_FakeAppUpdateRepository repo, {Duration? interval}) {
  return AppUpdateCubit(
    checkForUpdate: CheckForUpdateUseCase(repo),
    getInstalledVersion: GetInstalledVersionUseCase(repo),
    getAutoDialogSuppressed: GetAutoUpdateDialogSuppressedUseCase(repo),
    setAutoDialogSuppressed: SetAutoUpdateDialogSuppressedUseCase(repo),
    checkInterval: interval ?? const Duration(hours: 6),
  );
}

void main() {
  group('AppUpdateCubit', () {
    test('automatic check increments autoPromptSignal repeatedly when outdated and not suppressed', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedResult()),
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.checkAutomatically();
      expect(cubit.state.status, AppUpdateStatus.updateAvailable);
      expect(cubit.state.autoPromptSignal, 1);

      await cubit.checkAutomatically();
      expect(cubit.state.autoPromptSignal, 2);
      expect(repo.checkCallCount, 2);
    });

    test('suppressing automatic dialogs does NOT disable automatic detection or manual checks', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedResult()),
        suppressed: true,
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.checkAutomatically();
      expect(repo.checkCallCount, 1);
      expect(cubit.state.status, AppUpdateStatus.updateAvailable);
      expect(cubit.state.isUpdateAvailable, isTrue);
      expect(cubit.state.autoPromptSignal, 0);

      await cubit.checkManually();
      expect(repo.checkCallCount, 2);
      expect(cubit.state.status, AppUpdateStatus.updateAvailable);
      expect(cubit.state.autoPromptSignal, 0);
    });

    test('automatic check failure stays silent and preserves prior status', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: const AppUpdateError(
          AppUpdateFailure(type: AppUpdateFailureType.network),
        ),
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.checkAutomatically();
      expect(cubit.state.status, AppUpdateStatus.initial);
      expect(cubit.state.failureType, isNull);
      expect(cubit.state.autoPromptSignal, 0);
    });

    blocTest<AppUpdateCubit, AppUpdateState>(
      'manual check transitions checking -> upToDate and checking -> failure',
      build: () {
        final repo = _FakeAppUpdateRepository(
          nextCheckResult: AppUpdateSuccess(_upToDateResult()),
          suppressed: true,
        );
        return _buildCubit(repo);
      },
      act: (cubit) => cubit.checkManually(),
      expect: () => [
        const AppUpdateState(
          status: AppUpdateStatus.checking,
          isAutoDialogSuppressed: true,
        ),
        AppUpdateState(
          status: AppUpdateStatus.upToDate,
          installedVersion: '1.1.0',
          checkResult: _upToDateResult(),
          isAutoDialogSuppressed: true,
        ),
      ],
    );

    test('manual check emits failure state on error', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: const AppUpdateError(
          AppUpdateFailure(type: AppUpdateFailureType.noReleaseFound),
        ),
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.checkManually();
      expect(cubit.state.status, AppUpdateStatus.failure);
      expect(cubit.state.failureType, AppUpdateFailureType.noReleaseFound);
    });

    test('setAutoDialogSuppressed persists preference and updates state', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedResult()),
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.setAutoDialogSuppressed(true);
      expect(repo.suppressed, isTrue);
      expect(cubit.state.isAutoDialogSuppressed, isTrue);
    });

    test('startPeriodicChecks runs on start and periodically until closed', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedResult()),
      );
      final cubit = _buildCubit(
        repo,
        interval: const Duration(milliseconds: 30),
      );

      cubit.startPeriodicChecks();
      await Future<void>.delayed(const Duration(milliseconds: 85));
      await cubit.close();

      expect(repo.checkCallCount, greaterThanOrEqualTo(2));
    });

    test('loadInstalledVersion populates installedVersion from repository', () async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedResult()),
        installedVersionResult: const AppUpdateSuccess(
          SemanticVersion(major: 2, minor: 3, patch: 4),
        ),
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      await cubit.loadInstalledVersion();
      expect(cubit.state.installedVersion, '2.3.4');
    });
  });
}
