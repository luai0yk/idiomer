import 'package:equatable/equatable.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';

/// Functional result wrapper for update-check operations.
sealed class AppUpdateResult<T> extends Equatable {
  const AppUpdateResult();

  R when<R>({
    required R Function(T data) success,
    required R Function(AppUpdateFailure failure) failure,
  });
}

final class AppUpdateSuccess<T> extends AppUpdateResult<T> {
  final T data;

  const AppUpdateSuccess(this.data);

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(AppUpdateFailure failure) failure,
  }) => success(data);

  @override
  List<Object?> get props => [data];
}

final class AppUpdateError<T> extends AppUpdateResult<T> {
  final AppUpdateFailure error;

  const AppUpdateError(this.error);

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(AppUpdateFailure failure) failure,
  }) => failure(error);

  @override
  List<Object?> get props => [error];
}
