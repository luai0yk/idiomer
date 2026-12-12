import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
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
import 'package:idiomer/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:idiomer/features/settings/presentation/pages/about_page.dart';
import 'package:idiomer/main.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/input/my_checkbox.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_indicator.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppUpdateRepository implements AppUpdateRepository {
  AppUpdateResult<AppUpdateCheckResult> nextCheckResult;
  Completer<AppUpdateResult<AppUpdateCheckResult>>? pendingCheck;
  bool suppressed;
  int checkCount = 0;

  _FakeAppUpdateRepository({
    required this.nextCheckResult,
    this.suppressed = false,
  });

  @override
  Future<AppUpdateResult<AppUpdateCheckResult>> checkForUpdate() async {
    checkCount++;
    if (pendingCheck != null) {
      return pendingCheck!.future;
    }
    return nextCheckResult;
  }

  @override
  Future<AppUpdateResult<SemanticVersion>> getInstalledVersion() async =>
      const AppUpdateSuccess(SemanticVersion(major: 1, minor: 0, patch: 7));

  @override
  bool isAutoUpdateDialogSuppressed() => suppressed;

  @override
  Future<void> setAutoUpdateDialogSuppressed(bool value) async {
    suppressed = value;
  }
}

AppUpdateCheckResult _outdatedCheck({String releaseNotes = 'Added offline mode'}) {
  return AppUpdateCheckResult(
    currentVersion: const SemanticVersion(major: 1, minor: 0, patch: 7),
    latestRelease: AppReleaseInfo(
      tagName: 'v1.2.0',
      version: const SemanticVersion(major: 1, minor: 2, patch: 0),
      releaseNotes: releaseNotes,
    ),
    checkedAt: DateTime(2026, 12, 12),
  );
}

AppUpdateCubit _buildCubit(_FakeAppUpdateRepository repo) {
  return AppUpdateCubit(
    checkForUpdate: CheckForUpdateUseCase(repo),
    getInstalledVersion: GetInstalledVersionUseCase(repo),
    getAutoDialogSuppressed: GetAutoUpdateDialogSuppressedUseCase(repo),
    setAutoDialogSuppressed: SetAutoUpdateDialogSuppressedUseCase(repo),
  );
}

void main() {
  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await initDependencies();
  });

  tearDown(() async {
    await sl.reset();
  });

  Widget wrapApp(Widget home) {
    return MaterialApp(
      navigatorKey: AppNavigator.key,
      theme: const MaterialTheme().light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }

  group('AppUpdateDialog', () {
    testWidgets('displays versions, release notes, fallback text, and persists opt-out', (
      tester,
    ) async {
      bool? persistedSuppressed;
      final openedUrls = <String>[];

      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => AppUpdateDialog.show(
                  checkResult: _outdatedCheck(),
                  onSuppressChanged: (suppressed) async {
                    persistedSuppressed = suppressed;
                  },
                  onOpenUrl: (url) async {
                    openedUrls.add(url);
                    return true;
                  },
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Update Available'), findsOneWidget);
      final dialog = tester.widget<MyDialog>(find.byType(MyDialog));
      expect(dialog.status, DialogStatus.standard);
      expect(dialog.statusIcon, isNull);
      expect(find.byType(MyCheckbox), findsOneWidget);
      expect(find.text('1.0.7'), findsOneWidget);
      expect(find.text('1.2.0'), findsOneWidget);
      expect(find.text('Added offline mode'), findsOneWidget);
      expect(find.text("Don't show again"), findsOneWidget);

      await tester.ensureVisible(find.text("Don't show again"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Don't show again"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(find.byType(AppUpdateDialog), findsNothing);
      expect(persistedSuppressed, isTrue);
      expect(openedUrls, isEmpty);
    });

    testWidgets('Download button opens AppConstants.appUrl and shows toast on failure', (
      tester,
    ) async {
      final openedUrls = <String>[];
      var shouldSucceed = false;

      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => AppUpdateDialog.show(
                  checkResult: _outdatedCheck(releaseNotes: ''),
                  onSuppressChanged: (_) async {},
                  onOpenUrl: (url) async {
                    openedUrls.add(url);
                    return shouldSucceed;
                  },
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(
        find.text('No release notes were provided for this release.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Download'));
      await tester.pump();

      expect(openedUrls, [AppConstants.appUrl]);
      expect(find.byType(MyToast), findsOneWidget);
      expect(find.text("Couldn't open link."), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('scrolls cleanly when release notes are long', (tester) async {
      final longNotes = List.generate(30, (i) => 'Line ${i + 1}: changelog item').join('\n');

      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => AppUpdateDialog.show(
                  checkResult: _outdatedCheck(releaseNotes: longNotes),
                  onSuppressChanged: (_) async {},
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(AppUpdateDialog), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text("Don't show again"),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text("Don't show again"), findsOneWidget);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
    });

    testWidgets('filters bilingual release notes according to active locale', (
      tester,
    ) async {
      const bilingualNotes = '''
## English
- English changelog line

## العربية
- ملاحظة التحديث بالعربية
''';

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: AppNavigator.key,
          locale: const Locale('ar'),
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AppUpdateDialog(
              checkResult: _outdatedCheck(releaseNotes: bilingualNotes),
              onSuppressChanged: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('- ملاحظة التحديث بالعربية'), findsOneWidget);
      expect(find.text('- English changelog line'), findsNothing);
    });
  });

  group('AboutPage update section', () {
    testWidgets('displays up-to-date, failure, and update-available states regardless of auto-dialog opt-out', (
      tester,
    ) async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedCheck()),
        suppressed: true,
      );
      final cubit = _buildCubit(repo);
      addTearDown(cubit.close);

      final openedUrls = <String>[];

      await tester.pumpWidget(
        wrapApp(
          BlocProvider<AppUpdateCubit>.value(
            value: cubit,
            child: AboutPage(
              appVersionLoader: () async => '1.0.7',
              onOpenUrl: (url) async {
                openedUrls.add(url);
                return true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Version 1.0.7'), findsOneWidget);
      expect(find.text('Updates'), findsOneWidget);
      expect(find.text('Installed: 1.0.7'), findsNothing);
      expect(find.text('Check'), findsOneWidget);

      // Manual check finds update even when automatic dialog is suppressed.
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();

      expect(find.text('Version 1.2.0 is available'), findsOneWidget);
      expect(find.text('Added offline mode'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);

      await tester.ensureVisible(find.text('Download'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(openedUrls, [AppConstants.appUrl]);

      // Manual check transitions to failure on network error.
      repo.nextCheckResult = const AppUpdateError(
        AppUpdateFailure(type: AppUpdateFailureType.network),
      );
      await tester.scrollUntilVisible(
        find.text('Check'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(
        find.text('Network error while checking for updates.'),
        findsOneWidget,
      );

      // Manual check transitions to already up to date (no version in subtitle).
      repo.nextCheckResult = AppUpdateSuccess(
        AppUpdateCheckResult(
          currentVersion: const SemanticVersion(major: 1, minor: 2, patch: 0),
          latestRelease: const AppReleaseInfo(
            tagName: 'v1.2.0',
            version: SemanticVersion(major: 1, minor: 2, patch: 0),
            releaseNotes: '',
          ),
          checkedAt: DateTime(2026, 12, 12),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(find.text("You're already up to date"), findsOneWidget);
      expect(find.text('Installed: 1.2.0'), findsNothing);
      expect(find.text('Version 1.2.0 is available'), findsNothing);

      // Checking state shows loading indicator while request is in flight.
      final completer = Completer<AppUpdateResult<AppUpdateCheckResult>>();
      repo.pendingCheck = completer;
      await tester.tap(find.text('Check'));
      await tester.pump();
      expect(find.text('Checking for updates...'), findsOneWidget);
      expect(find.byType(MyProgressIndicator), findsOneWidget);

      completer.complete(AppUpdateSuccess(_outdatedCheck()));
      repo.pendingCheck = null;
      await tester.pumpAndSettle();
      expect(find.text('Version 1.2.0 is available'), findsOneWidget);
    });
  });

  group('MyApp automatic update dialog integration', () {
    testWidgets('shows update dialog automatically when outdated and respects opt-out', (
      tester,
    ) async {
      final repo = _FakeAppUpdateRepository(
        nextCheckResult: AppUpdateSuccess(_outdatedCheck()),
      );
      await sl.unregister<AppUpdateRepository>();
      sl.registerLazySingleton<AppUpdateRepository>(() => repo);

      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.about,
        routes: [
          GoRoute(
            path: AppRoutes.about,
            builder: (context, state) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MyApp(
          key: const ValueKey('launch-1'),
          router: router,
          initialLocation: AppRoutes.about,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppUpdateDialog), findsOneWidget);

      // Opt out and dismiss.
      await tester.ensureVisible(find.text("Don't show again"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Don't show again"));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.byType(AppUpdateDialog), findsNothing);
      expect(repo.suppressed, isTrue);

      // Re-mount app: automatic check still runs, but dialog is suppressed.
      final router2 = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.about,
        routes: [
          GoRoute(
            path: AppRoutes.about,
            builder: (context, state) => const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(router2.dispose);

      await tester.pumpWidget(
        MyApp(
          key: const ValueKey('launch-2'),
          router: router2,
          initialLocation: AppRoutes.about,
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.checkCount, greaterThanOrEqualTo(2));
      expect(find.byType(AppUpdateDialog), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });
}
