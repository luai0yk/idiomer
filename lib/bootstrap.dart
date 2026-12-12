import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_locale_config.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_router.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/config/app_config.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/services/notifications/notification_service.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_cubit.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_state.dart';
import 'package:idiomer/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:idiomer/features/db_setup/domain/usecases/check_database_ready_usecase.dart';
import 'package:idiomer/features/reminders/domain/usecases/sync_reminder_notifications_usecase.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_state.dart';

Future<String> resolveInitialLocation({
  required CheckDatabaseReadyUseCase checkDatabaseReady,
}) async {
  try {
    final isDbReady = await checkDatabaseReady();
    if (isDbReady) {
      return SettingsHelper.routeForDefaultTab(SettingsHelper.defaultTab);
    }
  } catch (error, stackTrace) {
    if (kDebugMode) {
      debugPrint('Failed to check database readiness: $error\n$stackTrace');
    }
  }
  return AppRoutes.dbSetup;
}

/// Shared bootstrapping procedure for development and production flavors.
Future<void> bootstrap(AppConfig config) async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  AppConfig.initialize(config);

  // Keep native splash visible until dependencies and pre-downloaded DB check complete.
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  var initialLocation = AppRoutes.dbSetup;
  int? launchContentId;
  try {
    await initDependencies();
    initialLocation = await resolveInitialLocation(
      checkDatabaseReady: sl<CheckDatabaseReadyUseCase>(),
    );
    if (initialLocation != AppRoutes.dbSetup) {
      await preloadMainTabData();
    }
    final notificationService = sl<NotificationService>();
    await notificationService.init();
    final payload = await notificationService.getLaunchNotificationPayload();
    final parsedId = int.tryParse(payload ?? '');
    if (parsedId != null &&
        parsedId > 0 &&
        initialLocation != AppRoutes.dbSetup) {
      launchContentId = parsedId;
    }
  } finally {
    FlutterNativeSplash.remove();
  }

  runApp(
    MyApp(
      initialLocation: initialLocation,
      initialNotificationContentId: launchContentId,
    ),
  );
}

class MyApp extends StatefulWidget {
  final GoRouter? router;
  final String? initialLocation;
  final int? initialNotificationContentId;

  const MyApp({
    super.key,
    this.router,
    this.initialLocation,
    this.initialNotificationContentId,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // Keep GoRouter instance stable across SettingsCubit theme/locale rebuilds.
  late final GoRouter _router =
      widget.router ??
      AppRouter.createRouter(
        initialLocation: widget.initialLocation ?? AppRoutes.dbSetup,
      );

  StreamSubscription<String?>? _notificationTapSub;
  late final AppUpdateCubit? _appUpdateCubit =
      sl.isRegistered<AppUpdateCubit>() ? sl<AppUpdateCubit>() : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    if (sl.isRegistered<NotificationService>()) {
      _notificationTapSub = sl<NotificationService>().onNotificationTap.listen(
        _handleNotificationPayload,
      );
    }

    if (widget.initialLocation != AppRoutes.dbSetup) {
      unawaited(_syncReminders());
      _appUpdateCubit?.startPeriodicChecks();
    }

    final initialContentId = widget.initialNotificationContentId;
    if (initialContentId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _router.push(AppRoutes.contentDetailPath(initialContentId));
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncReminders());
      if (widget.initialLocation != AppRoutes.dbSetup) {
        _appUpdateCubit?.onAppResumed();
      }
    }
  }

  Future<void> _handleNotificationPayload(String? payload) async {
    final contentId = int.tryParse(payload ?? '');
    if (contentId == null || contentId <= 0) return;

    if (sl.isRegistered<CheckDatabaseReadyUseCase>()) {
      final isReady = await sl<CheckDatabaseReadyUseCase>()();
      if (!isReady || !mounted) return;
    }

    _router.push(AppRoutes.contentDetailPath(contentId));
  }

  Future<void> _syncReminders({bool? showTranslation}) async {
    if (!sl.isRegistered<SyncReminderNotificationsUseCase>()) return;
    if (sl.isRegistered<CheckDatabaseReadyUseCase>()) {
      final isReady = await sl<CheckDatabaseReadyUseCase>()();
      if (!isReady) return;
    }

    final resolvedLocale = AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == SettingsHelper.currentLangCode,
      orElse: () => AppLocalizations.supportedLocales.first,
    );
    final l10n = lookupAppLocalizations(resolvedLocale);

    try {
      await sl<SyncReminderNotificationsUseCase>()(
        showTranslation: showTranslation ?? SettingsHelper.showTranslation,
        channelName: l10n.learningReminders,
        channelDescription: l10n.reminderChannelDescription,
      );
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Failed to sync reminders: $error\n$stackTrace');
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationTapSub?.cancel();
    unawaited(_appUpdateCubit?.close());
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(create: (_) => sl<SettingsCubit>()),
        if (_appUpdateCubit != null)
          BlocProvider<AppUpdateCubit>.value(value: _appUpdateCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SettingsCubit, SettingsState>(
            listenWhen: (previous, current) =>
                previous.showTranslation != current.showTranslation,
            listener: (_, state) {
              unawaited(_syncReminders(showTranslation: state.showTranslation));
            },
          ),
          if (_appUpdateCubit != null)
            BlocListener<AppUpdateCubit, AppUpdateState>(
              listenWhen: (previous, current) =>
                  previous.autoPromptSignal != current.autoPromptSignal &&
                  current.checkResult != null,
              listener: (context, state) {
                final checkResult = state.checkResult;
                if (checkResult == null) return;
                unawaited(
                  AppUpdateDialog.show(
                    checkResult: checkResult,
                    onSuppressChanged: (suppressed) => context
                        .read<AppUpdateCubit>()
                        .setAutoDialogSuppressed(suppressed),
                  ),
                );
              },
            ),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settingsState) {
            return MaterialApp.router(
              routerConfig: _router,
              title: AppConfig.current.appName,
              debugShowCheckedModeBanner: false,
              theme: const MaterialTheme().light(),
              darkTheme: const MaterialTheme().dark(),
              themeMode: settingsState.themeMode,
              supportedLocales: AppLocaleConfig.supportedLocales,
              localizationsDelegates: AppLocaleConfig.localizationsDelegates,
              localeResolutionCallback: AppLocaleConfig.resolve,
              locale: settingsState.locale,
              builder: (context, child) {
                final theme = Theme.of(context);

                final textTheme = MaterialTheme.responsiveTextTheme(context)
                    .apply(
                      bodyColor: theme.colorScheme.onSurface,
                      displayColor: theme.colorScheme.onSurface,
                      fontFamily: AppConstants.fontFamily,
                    );

                final systemOverlayStyle = SystemUiOverlayStyle(
                  systemNavigationBarColor: theme.colorScheme.surface,
                  systemNavigationBarIconBrightness:
                      theme.brightness == Brightness.light
                      ? Brightness.dark
                      : Brightness.light,
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: theme.brightness == Brightness.light
                      ? Brightness.dark
                      : Brightness.light,
                  statusBarBrightness: theme.brightness == Brightness.light
                      ? Brightness.light
                      : Brightness.dark,
                );

                Widget appContent = child ?? const SizedBox.shrink();

                if (AppConfig.isDev) {
                  appContent = Directionality(
                    textDirection:
                        Directionality.maybeOf(context) ?? TextDirection.ltr,
                    child: Banner(
                      message: 'DEV',
                      location: BannerLocation.topEnd,
                      color: const Color(0xFFE65100),
                      textStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                      child: appContent,
                    ),
                  );
                }

                return Theme(
                  data: theme.copyWith(textTheme: textTheme),
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: systemOverlayStyle,
                    child: appContent,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
