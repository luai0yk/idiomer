import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/core/database/database_paths.dart';
import 'package:idiomer/features/db_setup/data/datasources/db_setup_local_datasource.dart';
import 'package:idiomer/features/db_setup/data/repositories/db_setup_repository_impl.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/domain/usecases/check_database_ready_usecase.dart';
import 'package:idiomer/features/db_setup/domain/usecases/initialize_database_usecase.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_cubit.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalDataSource extends Mock implements DbSetupLocalDataSource {}

void main() {
  late _MockLocalDataSource local;
  late DbSetupRepositoryImpl repository;
  late Directory tempDir;

  setUp(() async {
    local = _MockLocalDataSource();
    repository = DbSetupRepositoryImpl(local: local);
    tempDir = await Directory.systemTemp.createTemp('idiomer_setup_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'isDatabaseReady delegates to local data source validity check',
    () async {
      final useCase = CheckDatabaseReadyUseCase(repository);

      when(() => local.isDatabaseValid()).thenAnswer((_) async => true);
      expect(await useCase(), isTrue);

      when(() => local.isDatabaseValid()).thenAnswer((_) async => false);
      expect(await useCase(), isFalse);
    },
  );

  test('skips extraction when local database is already valid', () async {
    when(() => local.isDatabaseValid()).thenAnswer((_) async => true);

    final events = await repository.initializeDatabase().toList();

    expect(events, const [DbSetupProgress.checking(), DbSetupProgress.ready()]);
    verifyNever(
      () => local.extractArchive(onProgress: any(named: 'onProgress')),
    );
  });

  test(
    'extracts from asset and verifies database with progress updates',
    () async {
      when(() => local.isDatabaseValid()).thenAnswer((_) async => false);
      when(() => local.cleanupTempFiles()).thenAnswer((_) async {});
      when(
        () => local.extractArchive(onProgress: any(named: 'onProgress')),
      ).thenAnswer((invocation) async {
        final onProgress =
            invocation.namedArguments[#onProgress] as void Function(double);
        onProgress(0.5);
        onProgress(1.0);
      });
      when(() => local.verifyDatabase()).thenAnswer((_) async {});

      final events = await repository.initializeDatabase().toList();

      expect(events.map((e) => e.stage).toList(), [
        DbSetupStage.checking,
        DbSetupStage.extracting,
        DbSetupStage.extracting,
        DbSetupStage.extracting,
        DbSetupStage.verifying,
        DbSetupStage.ready,
      ]);
    },
  );

  test('cleans up temp files and emits error when extraction fails', () async {
    when(() => local.isDatabaseValid()).thenAnswer((_) async => false);
    when(() => local.cleanupTempFiles()).thenAnswer((_) async {});
    when(
      () => local.extractArchive(onProgress: any(named: 'onProgress')),
    ).thenThrow(const DbExtractionException('Corrupt archive'));

    final events = await repository.initializeDatabase().toList();

    expect(events.last.stage, DbSetupStage.error);
    expect(events.last.errorType, DbSetupErrorType.extractionFailed);
    verify(() => local.cleanupTempFiles()).called(2);
  });

  test(
    'DbSetupLocalDataSourceImpl extracts bundled assets/db/idiomer.7z into database file',
    () async {
      final paths = DatabasePaths(directoryProvider: () async => tempDir);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final dataSource = DbSetupLocalDataSourceImpl(
        paths: paths,
        database: db,
        assetLoader: (key) async {
          final bytes = await File(key).readAsBytes();
          return ByteData.sublistView(bytes);
        },
      );

      final progressUpdates = <double>[];
      await dataSource.extractArchive(onProgress: progressUpdates.add);

      final dbFile = await paths.getDatabaseFile();
      expect(await dbFile.exists(), isTrue);
      expect(await dbFile.length(), greaterThan(0));
      expect(progressUpdates, isNotEmpty);
      expect(progressUpdates.last, 1.0);
    },
  );

  test(
    'DbSetupRepositoryImpl extracts and verifies bundled idiomer.7z with AppDatabase',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final paths = DatabasePaths(directoryProvider: () async => tempDir);
      final db = AppDatabase(null, paths);
      addTearDown(db.close);

      final dataSource = DbSetupLocalDataSourceImpl(paths: paths, database: db);
      final realRepo = DbSetupRepositoryImpl(local: dataSource);

      final events = await realRepo.initializeDatabase().toList();
      expect(
        events.last.stage,
        DbSetupStage.ready,
        reason: 'Error: ${events.last.errorType} ${events.last.errorDetail}',
      );
    },
  );

  test(
    'DbSetupRepositoryImpl recovers when existing database file is invalid/corrupted',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final paths = DatabasePaths(directoryProvider: () async => tempDir);
      final dbFile = await paths.getDatabaseFile();
      await dbFile.parent.create(recursive: true);
      await dbFile.writeAsString('not a valid sqlite database');

      final db = AppDatabase(null, paths);
      addTearDown(db.close);

      final dataSource = DbSetupLocalDataSourceImpl(paths: paths, database: db);
      final realRepo = DbSetupRepositoryImpl(local: dataSource);

      final events = await realRepo.initializeDatabase().toList();
      expect(
        events.last.stage,
        DbSetupStage.ready,
        reason: 'Error: ${events.last.errorType} ${events.last.errorDetail}',
      );
    },
  );

  blocTest<DbSetupCubit, DbSetupState>(
    'DbSetupCubit streams progress and supports retry',
    build: () {
      var attempts = 0;
      when(() => local.isDatabaseValid()).thenAnswer((_) async => false);
      when(() => local.cleanupTempFiles()).thenAnswer((_) async {});
      when(
        () => local.extractArchive(onProgress: any(named: 'onProgress')),
      ).thenAnswer((_) async {
        attempts++;
        if (attempts == 1) {
          throw const DbExtractionException('Temporary error');
        }
      });
      when(() => local.verifyDatabase()).thenAnswer((_) async {});

      return DbSetupCubit(
        initializeDatabase: InitializeDatabaseUseCase(repository),
      );
    },
    act: (cubit) async {
      await cubit.startSetup();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      cubit.retry();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    expect: () => containsAllInOrder([
      const DbSetupState(stage: DbSetupStage.checking),
      const DbSetupState(
        stage: DbSetupStage.error,
        errorType: DbSetupErrorType.extractionFailed,
        errorDetail: 'Temporary error',
      ),
      const DbSetupState(stage: DbSetupStage.checking),
      const DbSetupState(stage: DbSetupStage.ready, progress: 1.0),
    ]),
  );
}
