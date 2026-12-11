import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/routes/app_router.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/config/app_config.dart';
import 'package:idiomer/core/config/app_environment.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/domain/repositories/db_setup_repository.dart';
import 'package:idiomer/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDbSetupRepository implements DbSetupRepository {
  @override
  Future<bool> isDatabaseReady() async => false;

  @override
  Stream<DbSetupProgress> initializeDatabase() => const Stream.empty();
}

void main() {
  group('AppEnvironment & AppConfig', () {
    tearDown(() {
      AppConfig.initialize(
        const AppConfig(environment: AppEnvironment.prod, appName: 'Idiomer'),
      );
    });

    test('AppEnvironment exposes names, displayNames, and flags', () {
      expect(AppEnvironment.dev.isDev, isTrue);
      expect(AppEnvironment.dev.isProd, isFalse);
      expect(AppEnvironment.dev.name, 'dev');
      expect(AppEnvironment.dev.displayName, 'Idiomer Dev');

      expect(AppEnvironment.prod.isProd, isTrue);
      expect(AppEnvironment.prod.isDev, isFalse);
      expect(AppEnvironment.prod.name, 'prod');
      expect(AppEnvironment.prod.displayName, 'Idiomer');
    });

    test('AppConfig.initialize updates current environment and appName', () {
      AppConfig.initialize(
        const AppConfig(
          environment: AppEnvironment.dev,
          appName: 'Idiomer Dev',
        ),
      );
      expect(AppConfig.currentEnvironment, AppEnvironment.dev);
      expect(AppConfig.isDev, isTrue);
      expect(AppConfig.isProd, isFalse);
      expect(AppConfig.current.appName, 'Idiomer Dev');

      AppConfig.initialize(
        const AppConfig(environment: AppEnvironment.prod, appName: 'Idiomer'),
      );
      expect(AppConfig.currentEnvironment, AppEnvironment.prod);
      expect(AppConfig.isProd, isTrue);
      expect(AppConfig.isDev, isFalse);
      expect(AppConfig.current.appName, 'Idiomer');
    });
  });

  group('MyApp flavor banner', () {
    late AppDatabase testDb;

    setUp(() async {
      await sl.reset();
      SharedPreferences.setMockInitialValues({});
      testDb = AppDatabase(NativeDatabase.memory());
      await initDependencies(
        database: testDb,
        dbSetupRepository: _FakeDbSetupRepository(),
      );
    });

    tearDown(() async {
      AppConfig.initialize(
        const AppConfig(environment: AppEnvironment.prod, appName: 'Idiomer'),
      );
      await sl.reset();
    });

    testWidgets('shows DEV banner when AppConfig.isDev is true', (
      tester,
    ) async {
      AppConfig.initialize(
        const AppConfig(
          environment: AppEnvironment.dev,
          appName: 'Idiomer Dev',
        ),
      );

      final router = AppRouter.createRouter(initialLocation: AppRoutes.dbSetup);
      addTearDown(router.dispose);

      await tester.pumpWidget(MyApp(router: router));
      await tester.pump();

      final bannerFinder = find.byType(Banner);
      expect(bannerFinder, findsOneWidget);
      expect(tester.widget<Banner>(bannerFinder).message, 'DEV');

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'Idiomer Dev');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('hides DEV banner when AppConfig.isProd is true', (
      tester,
    ) async {
      AppConfig.initialize(
        const AppConfig(environment: AppEnvironment.prod, appName: 'Idiomer'),
      );

      final router = AppRouter.createRouter(initialLocation: AppRoutes.dbSetup);
      addTearDown(router.dispose);

      await tester.pumpWidget(MyApp(router: router));
      await tester.pump();

      expect(find.byType(Banner), findsNothing);

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.title, 'Idiomer');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });
}
