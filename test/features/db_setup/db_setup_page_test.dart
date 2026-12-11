import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/domain/repositories/db_setup_repository.dart';
import 'package:idiomer/features/db_setup/domain/usecases/initialize_database_usecase.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_cubit.dart';
import 'package:idiomer/features/db_setup/presentation/pages/db_setup_page.dart';
import 'package:idiomer/features/db_setup/presentation/widgets/db_setup_hero_card.dart';
import 'package:idiomer/features/db_setup/presentation/widgets/db_setup_progress_section.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_bar.dart';
import 'package:idiomer/shared/widgets/misc/my_stepper.dart';

class _ControlledDbSetupRepository implements DbSetupRepository {
  final Stream<DbSetupProgress> Function() onInitialize;

  _ControlledDbSetupRepository(this.onInitialize);

  @override
  Future<bool> isDatabaseReady() async => false;

  @override
  Stream<DbSetupProgress> initializeDatabase() => onInitialize();
}

void main() {
  Widget buildSubject({
    required DbSetupCubit cubit,
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) {
    return MaterialApp(
      locale: locale,
      theme: theme ?? const MaterialTheme().light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<DbSetupCubit>.value(
        value: cubit,
        child: const DbSetupPage(),
      ),
    );
  }

  testWidgets(
    'DbSetupPage displays hero card, flat stepper, percentage, and byte progress during download and extraction',
    (tester) async {
      final controller = StreamController<DbSetupProgress>();
      addTearDown(controller.close);

      final repo = _ControlledDbSetupRepository(() => controller.stream);
      final cubit = DbSetupCubit(
        initializeDatabase: InitializeDatabaseUseCase(repo),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(buildSubject(cubit: cubit));
      await tester.pump();

      expect(find.byType(DbSetupHeroCard), findsOneWidget);
      expect(find.byType(DbSetupProgressSection), findsOneWidget);
      expect(find.byType(MyStepper), findsOneWidget);
      expect(find.byType(MyProgressBar), findsOneWidget);
      expect(
        find.text(
          'Preparing your English–Arabic idioms, expressions, slang, proverbs & sayings',
        ),
        findsOneWidget,
      );
      expect(find.text('Checking local database...'), findsOneWidget);

      controller.add(
        const DbSetupProgress.downloading(
          progress: 0.5,
          receivedBytes: 5 * 1024 * 1024,
          totalBytes: 10 * 1024 * 1024,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Downloading database...'), findsOneWidget);
      expect(find.text('5.00 MB / 10.00 MB'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      controller.add(const DbSetupProgress.extracting(progress: 0.75));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Extracting database...'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);

      controller.add(const DbSetupProgress.verifying());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Verifying database...'), findsOneWidget);
    },
  );

  testWidgets(
    'DbSetupPage shows MyEmptyState for network failure and triggers retry',
    (tester) async {
      var attempts = 0;
      late StreamController<DbSetupProgress> secondAttemptController;

      final repo = _ControlledDbSetupRepository(() {
        attempts++;
        if (attempts == 1) {
          return Stream.value(
            const DbSetupProgress.error(
              errorType: DbSetupErrorType.networkError,
            ),
          );
        }
        secondAttemptController = StreamController<DbSetupProgress>();
        return secondAttemptController.stream;
      });
      final cubit = DbSetupCubit(
        initializeDatabase: InitializeDatabaseUseCase(repo),
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        buildSubject(cubit: cubit, theme: const MaterialTheme().dark()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MyEmptyState), findsOneWidget);
      expect(find.text('Download Failed'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      final heroTopDuringError = tester
          .getTopLeft(find.byType(DbSetupHeroCard))
          .dy;

      await tester.ensureVisible(find.text('Try Again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try Again'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(attempts, 2);
      expect(find.byType(DbSetupProgressSection), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(DbSetupHeroCard)).dy,
        heroTopDuringError,
      );

      await secondAttemptController.close();
    },
  );

  testWidgets('DbSetupPage renders Arabic RTL layout cleanly', (tester) async {
    final controller = StreamController<DbSetupProgress>();
    addTearDown(controller.close);

    final repo = _ControlledDbSetupRepository(() => controller.stream);
    final cubit = DbSetupCubit(
      initializeDatabase: InitializeDatabaseUseCase(repo),
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      buildSubject(cubit: cubit, locale: const Locale('ar')),
    );
    await tester.pump();

    expect(
      find.text(
        'جارٍ تجهيز مكتبة المصطلحات والعبارات والعامية والأمثال والأقوال',
      ),
      findsOneWidget,
    );
    expect(find.text('فحص'), findsOneWidget);
    expect(find.text('تحميل'), findsOneWidget);
    expect(find.text('استخراج'), findsOneWidget);
    expect(find.text('تحقق'), findsOneWidget);
  });
}
