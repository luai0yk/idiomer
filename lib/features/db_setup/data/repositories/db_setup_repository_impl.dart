import 'dart:async';

import 'package:idiomer/features/db_setup/data/datasources/db_setup_local_datasource.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/domain/repositories/db_setup_repository.dart';

class DbSetupRepositoryImpl implements DbSetupRepository {
  final DbSetupLocalDataSource _local;

  const DbSetupRepositoryImpl({required DbSetupLocalDataSource local})
    : _local = local;

  @override
  Future<bool> isDatabaseReady() => _local.isDatabaseValid();

  @override
  Stream<DbSetupProgress> initializeDatabase() {
    final controller = StreamController<DbSetupProgress>();

    Future<void> run() async {
      try {
        controller.add(const DbSetupProgress.checking());

        if (await _local.isDatabaseValid()) {
          controller.add(const DbSetupProgress.ready());
          await controller.close();
          return;
        }

        await _local.cleanupTempFiles();

        if (controller.isClosed) return;
        controller.add(const DbSetupProgress.extracting(progress: 0));
        await _local.extractArchive(
          onProgress: (progress) {
            if (!controller.isClosed) {
              controller.add(DbSetupProgress.extracting(progress: progress));
            }
          },
        );

        if (controller.isClosed) return;
        controller.add(const DbSetupProgress.verifying());
        await _local.verifyDatabase();

        if (!controller.isClosed) {
          controller.add(const DbSetupProgress.ready());
        }
      } on DbExtractionException catch (e) {
        await _local.cleanupTempFiles();
        if (!controller.isClosed) {
          controller.add(
            DbSetupProgress.error(
              errorType: DbSetupErrorType.extractionFailed,
              errorDetail: e.message,
            ),
          );
        }
      } on DbVerificationException catch (e) {
        await _local.cleanupTempFiles();
        if (!controller.isClosed) {
          controller.add(
            DbSetupProgress.error(
              errorType: DbSetupErrorType.verificationFailed,
              errorDetail: e.message,
            ),
          );
        }
      } catch (e) {
        await _local.cleanupTempFiles();
        if (!controller.isClosed) {
          controller.add(
            DbSetupProgress.error(
              errorType: DbSetupErrorType.unknown,
              errorDetail: e.toString(),
            ),
          );
        }
      } finally {
        if (!controller.isClosed) {
          await controller.close();
        }
      }
    }

    unawaited(run());
    return controller.stream;
  }
}
