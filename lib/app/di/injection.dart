import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/core/database/database_paths.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/services/notifications/notification_service.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/features/app_update/data/datasources/app_update_local_datasource.dart';
import 'package:idiomer/features/app_update/data/datasources/app_version_datasource.dart';
import 'package:idiomer/features/app_update/data/datasources/github_releases_remote_datasource.dart';
import 'package:idiomer/features/app_update/data/repositories/app_update_repository_impl.dart';
import 'package:idiomer/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:idiomer/features/app_update/domain/usecases/check_for_update_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/get_auto_update_dialog_suppressed_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/get_installed_version_usecase.dart';
import 'package:idiomer/features/app_update/domain/usecases/set_auto_update_dialog_suppressed_usecase.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_cubit.dart';
import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/content/data/repositories/content_repository_impl.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';
import 'package:idiomer/features/content/domain/usecases/clear_all_favorites_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/toggle_favorite_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_content_detail_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_contents_usecase.dart';
import 'package:idiomer/features/content/domain/usecases/watch_daily_content_usecase.dart';
import 'package:idiomer/features/content/presentation/bloc/content_bloc.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_cubit.dart';
import 'package:idiomer/features/db_setup/data/datasources/db_setup_local_datasource.dart';
import 'package:idiomer/features/db_setup/data/repositories/db_setup_repository_impl.dart';
import 'package:idiomer/features/db_setup/domain/repositories/db_setup_repository.dart';
import 'package:idiomer/features/db_setup/domain/usecases/check_database_ready_usecase.dart';
import 'package:idiomer/features/db_setup/domain/usecases/initialize_database_usecase.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_cubit.dart';
import 'package:idiomer/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:idiomer/features/flashcards/data/datasources/flashcards_local_datasource.dart';
import 'package:idiomer/features/flashcards/data/repositories/flashcards_repository_impl.dart';
import 'package:idiomer/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:idiomer/features/flashcards/domain/usecases/add_content_to_default_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/add_content_to_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/clear_all_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/create_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/delete_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/get_group_study_cards_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/move_content_to_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/remove_content_from_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/rename_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_groups_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_group_contents_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_groups_for_content_usecase.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_state.dart';
import 'package:idiomer/features/home/presentation/cubit/home_cubit.dart';
import 'package:idiomer/features/home/presentation/cubit/home_state.dart';
import 'package:idiomer/features/quiz/data/datasources/quiz_local_datasource.dart';
import 'package:idiomer/features/quiz/data/repositories/quiz_repository_impl.dart';
import 'package:idiomer/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:idiomer/features/quiz/domain/usecases/clear_all_quiz_attempts_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/delete_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/generate_quiz_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_logs_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/get_quiz_attempt_review_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/save_quiz_attempt_usecase.dart';
import 'package:idiomer/features/quiz/domain/usecases/watch_quiz_stats_usecase.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_overview_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_cubit.dart';
import 'package:idiomer/features/reminders/data/datasources/reminders_local_datasource.dart';
import 'package:idiomer/features/reminders/data/repositories/reminders_repository_impl.dart';
import 'package:idiomer/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:idiomer/features/reminders/domain/usecases/get_reminder_settings_usecase.dart';
import 'package:idiomer/features/reminders/domain/usecases/save_and_schedule_reminder_usecase.dart';
import 'package:idiomer/features/reminders/domain/usecases/sync_reminder_notifications_usecase.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_cubit.dart';
import 'package:idiomer/features/settings/data/datasources/licenses_local_data_source.dart';
import 'package:idiomer/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:idiomer/features/settings/data/repositories/licenses_repository_impl.dart';
import 'package:idiomer/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:idiomer/features/settings/domain/repositories/licenses_repository.dart';
import 'package:idiomer/features/settings/domain/repositories/settings_repository.dart';
import 'package:idiomer/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/load_licenses_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_content_tap_action_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_default_tab_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_flashcard_autoplay_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_language_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_show_translation_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_theme_mode_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_tts_accent_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_tts_speech_rate_usecase.dart';
import 'package:idiomer/features/settings/domain/usecases/update_tts_voice_usecase.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_cubit.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies({
  SharedPreferences? prefs,
  AppDatabase? database,
  DbSetupRepository? dbSetupRepository,
}) async {
  await CashService.instance.init(prefs);

  _initCore(database: database);
  _initAppUpdate();
  _initSettings();
  _initDbSetup(dbSetupRepository: dbSetupRepository);
  _initContent();
  _initFlashcards();
  _initQuiz();
  _initReminders();
  _initHome();
}

void _initCore({AppDatabase? database}) {
  if (!sl.isRegistered<CashService>()) {
    sl.registerSingleton<CashService>(CashService.instance);
  }
  if (!sl.isRegistered<DatabasePaths>()) {
    sl.registerLazySingleton<DatabasePaths>(() => const DatabasePaths());
  }
  if (!sl.isRegistered<TtsService>()) {
    sl.registerLazySingleton<TtsService>(
      () => TtsService(),
      dispose: (tts) => tts.dispose(),
    );
  }
  if (!sl.isRegistered<NotificationService>()) {
    sl.registerLazySingleton<NotificationService>(
      () => LocalNotificationService(),
      dispose: (service) => service.dispose(),
    );
  }
  if (!sl.isRegistered<AppDatabase>()) {
    if (database != null) {
      sl.registerSingleton<AppDatabase>(database, dispose: (db) => db.close());
    } else {
      sl.registerLazySingleton<AppDatabase>(
        () => AppDatabase(null, sl()),
        dispose: (db) => db.close(),
      );
    }
  }
}

void _initAppUpdate() {
  sl
    ..registerLazySingleton<AppVersionDataSource>(
      () => const AppVersionDataSourceImpl(),
    )
    ..registerLazySingleton<GithubReleasesRemoteDataSource>(
      () => GithubReleasesRemoteDataSourceImpl(),
    )
    ..registerLazySingleton<AppUpdateLocalDataSource>(
      () => AppUpdateLocalDataSourceImpl(cashService: sl()),
    )
    ..registerLazySingleton<AppUpdateRepository>(
      () => AppUpdateRepositoryImpl(
        versionDataSource: sl(),
        remoteDataSource: sl(),
        localDataSource: sl(),
      ),
    )
    ..registerLazySingleton<CheckForUpdateUseCase>(
      () => CheckForUpdateUseCase(sl()),
    )
    ..registerLazySingleton<GetInstalledVersionUseCase>(
      () => GetInstalledVersionUseCase(sl()),
    )
    ..registerLazySingleton<GetAutoUpdateDialogSuppressedUseCase>(
      () => GetAutoUpdateDialogSuppressedUseCase(sl()),
    )
    ..registerLazySingleton<SetAutoUpdateDialogSuppressedUseCase>(
      () => SetAutoUpdateDialogSuppressedUseCase(sl()),
    )
    ..registerFactory<AppUpdateCubit>(
      () => AppUpdateCubit(
        checkForUpdate: sl(),
        getInstalledVersion: sl(),
        getAutoDialogSuppressed: sl(),
        setAutoDialogSuppressed: sl(),
      ),
    );
}

void _initSettings() {
  sl
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(cashService: sl()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<GetSettingsUseCase>(() => GetSettingsUseCase(sl()))
    ..registerLazySingleton<UpdateThemeModeUseCase>(
      () => UpdateThemeModeUseCase(sl()),
    )
    ..registerLazySingleton<UpdateLanguageUseCase>(
      () => UpdateLanguageUseCase(sl()),
    )
    ..registerLazySingleton<UpdateShowTranslationUseCase>(
      () => UpdateShowTranslationUseCase(sl()),
    )
    ..registerLazySingleton<UpdateContentTapActionUseCase>(
      () => UpdateContentTapActionUseCase(sl()),
    )
    ..registerLazySingleton<UpdateDefaultTabUseCase>(
      () => UpdateDefaultTabUseCase(sl()),
    )
    ..registerLazySingleton<UpdateTtsAccentUseCase>(
      () => UpdateTtsAccentUseCase(sl()),
    )
    ..registerLazySingleton<UpdateTtsVoiceUseCase>(
      () => UpdateTtsVoiceUseCase(sl()),
    )
    ..registerLazySingleton<UpdateTtsSpeechRateUseCase>(
      () => UpdateTtsSpeechRateUseCase(sl()),
    )
    ..registerLazySingleton<UpdateFlashcardAutoplayUseCase>(
      () => UpdateFlashcardAutoplayUseCase(sl()),
    )
    ..registerFactory<SettingsCubit>(
      () => SettingsCubit(
        getSettings: sl(),
        updateThemeMode: sl(),
        updateLanguage: sl(),
        updateShowTranslation: sl(),
        updateContentTapAction: sl(),
        updateDefaultTab: sl(),
        updateTtsAccent: sl(),
        updateTtsVoice: sl(),
        updateTtsSpeechRate: sl(),
        updateFlashcardAutoplay: sl(),
        ttsService: sl(),
      ),
    )
    ..registerLazySingleton<LicensesLocalDataSource>(
      () => LicensesLocalDataSourceImpl(),
    )
    ..registerLazySingleton<LicensesRepository>(
      () => LicensesRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<LoadLicensesUseCase>(
      () => LoadLicensesUseCase(sl()),
    )
    ..registerFactory<LicensesCubit>(() => LicensesCubit(loadLicenses: sl()));
}

void _initDbSetup({DbSetupRepository? dbSetupRepository}) {
  sl
    ..registerLazySingleton<DbSetupLocalDataSource>(
      () => DbSetupLocalDataSourceImpl(paths: sl(), database: sl()),
    )
    ..registerLazySingleton<DbSetupRepository>(
      () => dbSetupRepository ?? DbSetupRepositoryImpl(local: sl()),
    )
    ..registerLazySingleton<CheckDatabaseReadyUseCase>(
      () => CheckDatabaseReadyUseCase(sl()),
    )
    ..registerLazySingleton<InitializeDatabaseUseCase>(
      () => InitializeDatabaseUseCase(sl()),
    )
    ..registerFactory<DbSetupCubit>(
      () => DbSetupCubit(initializeDatabase: sl(), onReady: preloadMainTabData),
    );
}

void _initContent() {
  sl
    ..registerLazySingleton<ContentLocalDataSource>(
      () => ContentLocalDataSourceImpl(database: sl()),
    )
    ..registerLazySingleton<ContentRepository>(
      () => ContentRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<WatchCategoriesUseCase>(
      () => WatchCategoriesUseCase(sl()),
    )
    ..registerLazySingleton<WatchContentsUseCase>(
      () => WatchContentsUseCase(sl()),
    )
    ..registerLazySingleton<WatchContentDetailUseCase>(
      () => WatchContentDetailUseCase(sl()),
    )
    ..registerLazySingleton<WatchDailyContentUseCase>(
      () => WatchDailyContentUseCase(sl()),
    )
    ..registerLazySingleton<ToggleFavoriteUseCase>(
      () => ToggleFavoriteUseCase(sl()),
    )
    ..registerLazySingleton<ClearAllFavoritesUseCase>(
      () => ClearAllFavoritesUseCase(sl()),
    )
    ..registerLazySingleton<ContentBloc>(
      () => ContentBloc(
        watchContents: sl(),
        watchCategories: sl(),
        toggleFavorite: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerLazySingleton<FavoritesBloc>(
      () => FavoritesBloc(
        watchContents: sl(),
        watchCategories: sl(),
        toggleFavorite: sl(),
        clearAllFavorites: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory<ContentDetailCubit>(
      () => ContentDetailCubit(
        watchContentDetail: sl(),
        toggleFavorite: sl(),
        watchGroupsForContent: sl(),
        watchAllFlashcardGroups: sl(),
        addContentToDefaultGroup: sl(),
        moveContentToGroup: sl(),
        createFlashcardGroup: sl(),
        removeContentFromGroup: sl(),
        watchCategories: sl(),
      ),
    );
}

void _initFlashcards() {
  sl
    ..registerLazySingleton<FlashcardsLocalDataSource>(
      () => FlashcardsLocalDataSourceImpl(
        database: sl(),
        contentLocalDataSource: sl(),
      ),
    )
    ..registerLazySingleton<FlashcardsRepository>(
      () => FlashcardsRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<WatchFlashcardGroupsUseCase>(
      () => WatchFlashcardGroupsUseCase(sl()),
    )
    ..registerLazySingleton<WatchFlashcardGroupUseCase>(
      () => WatchFlashcardGroupUseCase(sl()),
    )
    ..registerLazySingleton<WatchGroupContentsUseCase>(
      () => WatchGroupContentsUseCase(sl()),
    )
    ..registerLazySingleton<GetGroupStudyCardsUseCase>(
      () => GetGroupStudyCardsUseCase(sl()),
    )
    ..registerLazySingleton<WatchGroupsForContentUseCase>(
      () => WatchGroupsForContentUseCase(sl()),
    )
    ..registerLazySingleton<CreateFlashcardGroupUseCase>(
      () => CreateFlashcardGroupUseCase(sl()),
    )
    ..registerLazySingleton<RenameFlashcardGroupUseCase>(
      () => RenameFlashcardGroupUseCase(sl()),
    )
    ..registerLazySingleton<DeleteFlashcardGroupUseCase>(
      () => DeleteFlashcardGroupUseCase(sl()),
    )
    ..registerLazySingleton<ClearAllFlashcardGroupsUseCase>(
      () => ClearAllFlashcardGroupsUseCase(sl()),
    )
    ..registerLazySingleton<AddContentToGroupUseCase>(
      () => AddContentToGroupUseCase(sl()),
    )
    ..registerLazySingleton<AddContentToDefaultGroupUseCase>(
      () => AddContentToDefaultGroupUseCase(sl()),
    )
    ..registerLazySingleton<MoveContentToGroupUseCase>(
      () => MoveContentToGroupUseCase(sl()),
    )
    ..registerLazySingleton<RemoveContentFromGroupUseCase>(
      () => RemoveContentFromGroupUseCase(sl()),
    )
    ..registerLazySingleton<FlashcardsCubit>(
      () => FlashcardsCubit(
        watchGroups: sl(),
        createGroup: sl(),
        renameGroup: sl(),
        deleteGroup: sl(),
        clearAllGroups: sl(),
        watchCategories: sl(),
      ),
      dispose: (cubit) => cubit.close(),
    );
}

void _initQuiz() {
  sl
    ..registerLazySingleton<QuizLocalDataSource>(
      () => QuizLocalDataSourceImpl(database: sl()),
    )
    ..registerLazySingleton<QuizRepository>(
      () => QuizRepositoryImpl(localDataSource: sl()),
    )
    ..registerLazySingleton<GenerateQuizUseCase>(
      () => GenerateQuizUseCase(sl()),
    )
    ..registerLazySingleton<WatchQuizStatsUseCase>(
      () => WatchQuizStatsUseCase(sl()),
    )
    ..registerLazySingleton<SaveQuizAttemptUseCase>(
      () => SaveQuizAttemptUseCase(sl()),
    )
    ..registerLazySingleton<GetQuizAttemptReviewUseCase>(
      () => GetQuizAttemptReviewUseCase(sl()),
    )
    ..registerLazySingleton<GetQuizAttemptLogsUseCase>(
      () => GetQuizAttemptLogsUseCase(sl()),
    )
    ..registerLazySingleton<DeleteQuizAttemptUseCase>(
      () => DeleteQuizAttemptUseCase(sl()),
    )
    ..registerLazySingleton<ClearAllQuizAttemptsUseCase>(
      () => ClearAllQuizAttemptsUseCase(sl()),
    )
    ..registerFactory<QuizOverviewCubit>(
      () => QuizOverviewCubit(
        watchQuizStats: sl(),
        deleteQuizAttempt: sl(),
        clearAllQuizAttempts: sl(),
        getQuizAttemptReview: sl(),
        getQuizAttemptLogs: sl(),
        watchCategories: sl(),
      ),
    )
    ..registerFactory<QuizSessionCubit>(
      () => QuizSessionCubit(generateQuiz: sl(), saveQuizAttempt: sl()),
    )
    ..registerFactory<QuizReviewCubit>(
      () => QuizReviewCubit(getQuizAttemptReview: sl()),
    );
}

void _initReminders() {
  sl
    ..registerLazySingleton<RemindersLocalDataSource>(
      () => RemindersLocalDataSourceImpl(cashService: sl(), database: sl()),
    )
    ..registerLazySingleton<RemindersRepository>(
      () => RemindersRepositoryImpl(
        localDataSource: sl(),
        notificationService: sl(),
      ),
    )
    ..registerLazySingleton<GetReminderSettingsUseCase>(
      () => GetReminderSettingsUseCase(sl()),
    )
    ..registerLazySingleton<SaveAndScheduleReminderUseCase>(
      () => SaveAndScheduleReminderUseCase(sl()),
    )
    ..registerLazySingleton<SyncReminderNotificationsUseCase>(
      () => SyncReminderNotificationsUseCase(sl()),
    )
    ..registerFactory<ReminderCubit>(
      () => ReminderCubit(
        getSettings: sl(),
        saveAndSchedule: sl(),
        watchCategories: sl(),
      ),
    );
}

void _initHome() {
  sl.registerLazySingleton<HomeCubit>(
    () => HomeCubit(
      watchDailyContent: sl(),
      watchQuizStats: sl(),
      watchFlashcardGroups: sl(),
      watchCategories: sl(),
      toggleFavorite: sl(),
    ),
    dispose: (cubit) => cubit.close(),
  );
}

/// Preloads data for Home, Explore, Flashcards, and Favorites so the initial
/// UI after splash or database setup renders immediately without loading spinners.
Future<void> preloadMainTabData() async {
  Future<void> safeRun(Future<void> Function() task) async {
    try {
      await task();
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Preload task failed: $error\n$stackTrace');
      }
    }
  }

  await Future.wait([
    safeRun(() async {
      final cubit = sl<HomeCubit>();
      if (cubit.state.status == HomeStatus.initial) {
        await cubit.watchHome();
      }
    }),
    safeRun(() => sl<ContentBloc>().ensureLoaded()),
    safeRun(() async {
      final cubit = sl<FlashcardsCubit>();
      if (cubit.state.status == FlashcardsStatus.initial) {
        await cubit.watchAll();
      }
    }),
    safeRun(() => sl<FavoritesBloc>().ensureLoaded()),
  ]).timeout(const Duration(seconds: 10), onTimeout: () => const []);
}
