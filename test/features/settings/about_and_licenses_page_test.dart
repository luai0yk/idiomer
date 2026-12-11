import 'package:flutter/foundation.dart';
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
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/features/settings/domain/usecases/load_licenses_usecase.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_cubit.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:idiomer/features/settings/presentation/pages/about_page.dart';
import 'package:idiomer/features/settings/presentation/pages/licenses_page.dart';
import 'package:idiomer/features/settings/presentation/pages/settings_page.dart';
import 'package:idiomer/features/settings/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:idiomer/features/settings/presentation/widgets/license_details_sheet.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLicenseEntry extends LicenseEntry {
  @override
  final Iterable<String> packages;

  @override
  final Iterable<LicenseParagraph> paragraphs;

  _FakeLicenseEntry({required this.packages, required this.paragraphs});
}

class _MockLoadLicensesUseCase extends Mock implements LoadLicensesUseCase {}

void main() {
  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await initDependencies();
  });

  Widget wrapRouter({required GoRouter router, SettingsCubit? settingsCubit}) {
    final cubit = settingsCubit ?? sl<SettingsCubit>();
    if (settingsCubit == null) {
      addTearDown(cubit.close);
    }
    return BlocProvider<SettingsCubit>.value(
      value: cubit,
      child: MaterialApp.router(
        routerConfig: router,
        theme: const MaterialTheme().light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  Widget wrapWidget({required Widget child}) {
    final cubit = sl<SettingsCubit>();
    addTearDown(cubit.close);
    return BlocProvider<SettingsCubit>.value(
      value: cubit,
      child: MaterialApp(
        navigatorKey: AppNavigator.key,
        theme: const MaterialTheme().light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  testWidgets('SettingsPage shows About Idiomer and navigates to AboutPage', (
    tester,
  ) async {
    final router = GoRouter(
      navigatorKey: AppNavigator.key,
      initialLocation: AppRoutes.settings,
      routes: [
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => const SettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.about,
          builder: (context, state) =>
              AboutPage(appVersionLoader: () async => '1.0.6'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(wrapRouter(router: router));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('About Idiomer'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('ABOUT'), findsOneWidget);
    await tester.tap(find.text('About Idiomer'));
    await tester.pumpAndSettle();

    expect(find.byType(AboutPage), findsOneWidget);
    expect(find.text('Version 1.0.6'), findsOneWidget);
  });

  testWidgets(
    'AboutPage handles links, feedback bottom sheet, and licenses route',
    (tester) async {
      final openedUrls = <String>[];
      String? sentEmail;
      String? sentSubject;
      String? sentBody;
      var shouldOpenUrlSucceed = true;
      var shouldSendEmailSucceed = true;

      final mockLoadLicenses = _MockLoadLicensesUseCase();
      when(
        () => mockLoadLicenses(forceRefresh: any(named: 'forceRefresh')),
      ).thenAnswer((_) async => const []);

      final router = GoRouter(
        navigatorKey: AppNavigator.key,
        initialLocation: AppRoutes.about,
        routes: [
          GoRoute(
            path: AppRoutes.about,
            builder: (context, state) => AboutPage(
              appVersionLoader: () async => '2.1.0',
              onOpenUrl: (url) async {
                openedUrls.add(url);
                return shouldOpenUrlSucceed;
              },
              onSendEmail: ({required email, subject, body}) async {
                sentEmail = email;
                sentSubject = subject;
                sentBody = body;
                return shouldSendEmailSucceed;
              },
            ),
          ),
          GoRoute(
            path: AppRoutes.licenses,
            builder: (context, state) => BlocProvider(
              create: (_) =>
                  LicensesCubit(loadLicenses: mockLoadLicenses)..loadLicenses(),
              child: const LicensesPage(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(wrapRouter(router: router));
      await tester.pumpAndSettle();

      expect(find.byType(MyGradientHeader), findsOneWidget);
      expect(find.text('Version 2.1.0'), findsOneWidget);
      expect(find.text('Source Code'), findsOneWidget);
      expect(find.text('Contribute on GitHub'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(
        find.text('Read how your data and privacy are protected'),
        findsOneWidget,
      );
      expect(find.text('Contact & Feedback'), findsOneWidget);
      expect(
        find.text('Send feedback, suggestions, or report issues'),
        findsOneWidget,
      );
      expect(find.text('Open-Source Licenses'), findsOneWidget);
      expect(
        find.text('View third-party packages and their licenses'),
        findsOneWidget,
      );

      await tester.tap(find.text('Source Code'));
      await tester.pumpAndSettle();
      expect(openedUrls, [AppConstants.sourceCodeUrl]);

      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(openedUrls, [
        AppConstants.sourceCodeUrl,
        AppConstants.privacyPolicyUrl,
      ]);

      // Failed URL open shows error toast.
      shouldOpenUrlSucceed = false;
      await tester.tap(find.text('Source Code'));
      await tester.pump();
      expect(find.byType(MyToast), findsOneWidget);
      expect(find.text("Couldn't open link."), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Open feedback sheet, fail first to verify toast, then succeed.
      await tester.tap(find.text('Contact & Feedback'));
      await tester.pumpAndSettle();
      expect(find.byType(FeedbackBottomSheet), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Great app!');
      shouldSendEmailSucceed = false;
      await tester.tap(find.text('Send Email'));
      await tester.pump();
      expect(find.text('No email app found.'), findsOneWidget);
      expect(find.byType(FeedbackBottomSheet), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      shouldSendEmailSucceed = true;
      await tester.tap(find.text('Send Email'));
      await tester.pumpAndSettle();
      expect(find.byType(FeedbackBottomSheet), findsNothing);
      expect(sentEmail, AppConstants.feedbackEmail);
      expect(sentSubject, 'Idiomer - Contact & Feedback');
      expect(sentBody, 'Great app!');

      // Navigate to Open-Source Licenses page.
      await tester.ensureVisible(find.text('Open-Source Licenses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open-Source Licenses'));
      await tester.pumpAndSettle();
      expect(find.byType(LicensesPage), findsOneWidget);
    },
  );

  testWidgets('LicensesPage searches packages and opens LicenseDetailsSheet', (
    tester,
  ) async {
    final mockLoadLicenses = _MockLoadLicensesUseCase();
    final packages = [
      PackageLicenseData(
        packageName: 'flutter_bloc',
        licenses: [
          _FakeLicenseEntry(
            packages: const ['flutter_bloc'],
            paragraphs: const [
              LicenseParagraph('MIT License', LicenseParagraph.centeredIndent),
              LicenseParagraph('Permission is hereby granted...', 0),
            ],
          ),
        ],
      ),
      PackageLicenseData(
        packageName: 'go_router',
        licenses: [
          _FakeLicenseEntry(
            packages: const ['go_router'],
            paragraphs: const [
              LicenseParagraph('BSD-3-Clause', 0),
            ],
          ),
          _FakeLicenseEntry(
            packages: const ['go_router'],
            paragraphs: const [
              LicenseParagraph('Additional notice', 1),
            ],
          ),
        ],
      ),
    ];

    when(
      () => mockLoadLicenses(forceRefresh: any(named: 'forceRefresh')),
    ).thenAnswer((_) async => packages);

    final cubit = LicensesCubit(loadLicenses: mockLoadLicenses)..loadLicenses();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      wrapWidget(
        child: BlocProvider<LicensesCubit>.value(
          value: cubit,
          child: const LicensesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('flutter_bloc'), findsOneWidget);
    expect(find.text('1 license'), findsOneWidget);
    expect(find.text('go_router'), findsOneWidget);
    expect(find.text('2 licenses'), findsOneWidget);

    // Search with no match shows empty state with Clear button.
    await tester.enterText(find.byType(TextFormField), 'nonexistent');
    await tester.pumpAndSettle();
    expect(find.byType(MyEmptyState), findsOneWidget);
    expect(find.text('No results found'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('flutter_bloc'), findsOneWidget);
    expect(find.text('go_router'), findsOneWidget);

    // Tap go_router to open LicenseDetailsSheet.
    await tester.tap(find.text('go_router'));
    await tester.pumpAndSettle();

    expect(find.byType(LicenseDetailsSheet), findsOneWidget);
    expect(find.text('License 1'), findsOneWidget);
    expect(find.text('License 2'), findsOneWidget);
    expect(find.text('BSD-3-Clause'), findsOneWidget);
    expect(find.text('Additional notice'), findsOneWidget);
  });
}
