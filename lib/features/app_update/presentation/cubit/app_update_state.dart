import 'package:equatable/equatable.dart';
import 'package:idiomer/features/app_update/domain/entities/app_release_info.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_check_result.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';

enum AppUpdateStatus { initial, checking, updateAvailable, upToDate, failure }

const Object _sentinel = Object();

class AppUpdateState extends Equatable {
  final AppUpdateStatus status;
  final String? installedVersion;
  final AppUpdateCheckResult? checkResult;
  final AppUpdateFailureType? failureType;
  final bool isAutoDialogSuppressed;

  /// Monotonically incremented only when an automatic check detects a newer
  /// version and automatic update dialogs are not suppressed.
  final int autoPromptSignal;

  const AppUpdateState({
    this.status = AppUpdateStatus.initial,
    this.installedVersion,
    this.checkResult,
    this.failureType,
    this.isAutoDialogSuppressed = false,
    this.autoPromptSignal = 0,
  });

  bool get isChecking => status == AppUpdateStatus.checking;
  bool get isUpdateAvailable =>
      status == AppUpdateStatus.updateAvailable && checkResult != null;
  AppReleaseInfo? get latestRelease => checkResult?.latestRelease;

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    Object? installedVersion = _sentinel,
    Object? checkResult = _sentinel,
    Object? failureType = _sentinel,
    bool? isAutoDialogSuppressed,
    int? autoPromptSignal,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      installedVersion: identical(installedVersion, _sentinel)
          ? this.installedVersion
          : installedVersion as String?,
      checkResult: identical(checkResult, _sentinel)
          ? this.checkResult
          : checkResult as AppUpdateCheckResult?,
      failureType: identical(failureType, _sentinel)
          ? this.failureType
          : failureType as AppUpdateFailureType?,
      isAutoDialogSuppressed:
          isAutoDialogSuppressed ?? this.isAutoDialogSuppressed,
      autoPromptSignal: autoPromptSignal ?? this.autoPromptSignal,
    );
  }

  @override
  List<Object?> get props => [
    status,
    installedVersion,
    checkResult,
    failureType,
    isAutoDialogSuppressed,
    autoPromptSignal,
  ];
}
