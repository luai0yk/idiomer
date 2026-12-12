import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_sort_option.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/repositories/content_repository.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_content_item.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';
import 'package:idiomer/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:idiomer/features/reminders/domain/usecases/get_reminder_settings_usecase.dart';
import 'package:idiomer/features/reminders/domain/usecases/save_and_schedule_reminder_usecase.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_cubit.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_state.dart';
import 'package:idiomer/features/reminders/presentation/pages/reminder_page.dart';
import 'package:idiomer/features/reminders/presentation/widgets/reminder_filter_card.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:idiomer/shared/widgets/content/content_filter_sheet.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/tiles/my_expansion_tile.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeContentRepository implements ContentRepository {
  final List<CategoryEntity> categories;

  _FakeContentRepository(this.categories);

  @override
  Stream<List<CategoryEntity>> watchCategories() => Stream.value(categories);

  @override
  Future<void> clearAllFavorites() async {}

  @override
  Future<void> setFavorite(int contentId, {required bool isFavorite}) async {}

  @override
  Future<void> toggleFavorite(int contentId) async {}

  @override
  Stream<ContentDetailEntity?> watchContentDetail(int contentId) =>
      const Stream.empty();

  @override
  Stream<ContentDetailEntity?> watchDailyContent({DateTime? date}) =>
      const Stream.empty();

  @override
  Stream<List<ContentEntity>> watchContents({
    String query = '',
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
    int limit = 50,
    bool favoritesOnly = false,
    ContentSortOption sortOption = ContentSortOption.mostPopular,
  }) => const Stream.empty();
}

class _FakeRemindersRepository implements RemindersRepository {
  ReminderSettings savedSettings = const ReminderSettings();
  int applyCount = 0;
  ReminderScheduleOutcome? forcedOutcome;

  _FakeRemindersRepository();

  @override
  Future<ReminderScheduleOutcome> applyReminderSettings(
    ReminderSettings settings, {
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    DateTime? now,
  }) async {
    applyCount++;
    if (forcedOutcome != null) {
      return forcedOutcome!;
    }
    savedSettings = settings;
    return settings.isEnabled
        ? ReminderScheduleOutcome.scheduled
        : ReminderScheduleOutcome.disabled;
  }

  @override
  Future<void> cancelAllReminders() async {}

  @override
  Future<List<ReminderContentItem>> getContentsForFilters({
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  }) async => const [];

  @override
  ReminderSettings getReminderSettings() => savedSettings;

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) async {
    savedSettings = settings;
  }

  @override
  Future<void> syncScheduledNotifications({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    DateTime? now,
  }) async {}
}

void main() {
  const testCategories = [
    CategoryEntity(
      id: 2,
      displayOrder: 1,
      englishName: 'Business',
      arabicName: 'الأعمال',
    ),
    CategoryEntity(
      id: 5,
      displayOrder: 2,
      englishName: 'Emotions',
      arabicName: 'المشاعر',
    ),
  ];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await CashService.instance.init();
  });

  group('ReminderCubit', () {
    late _FakeRemindersRepository remindersRepo;
    late ReminderCubit cubit;

    setUp(() {
      remindersRepo = _FakeRemindersRepository();
      cubit = ReminderCubit(
        getSettings: GetReminderSettingsUseCase(remindersRepo),
        saveAndSchedule: SaveAndScheduleReminderUseCase(remindersRepo),
        watchCategories: WatchCategoriesUseCase(
          _FakeContentRepository(testCategories),
        ),
      )..load();
    });

    tearDown(() => cubit.close());

    test(
      'allows enabling and saving reminder with no filters (all content)',
      () async {
        cubit.setEnabled(true);
        await cubit.save(
          showTranslation: true,
          channelName: 'Idiom Reminders',
          channelDescription: 'Desc',
        );

        expect(cubit.state.feedback, ReminderFeedback.saved);
        expect(cubit.state.notifyFeedback, isTrue);
        expect(remindersRepo.applyCount, 1);
        expect(remindersRepo.savedSettings.isEnabled, isTrue);
        expect(remindersRepo.savedSettings.hasFilters, isFalse);
      },
    );

    test(
      'supports daily once/twice and weekly once/twice/three times',
      () async {
        cubit.selectCategory(2);
        cubit.setEnabled(true);

        // Daily twice -> 2 time slots
        cubit.changeTimesPerPeriod(2);
        expect(cubit.state.cadence, ReminderCadence.dailyTwice);
        expect(cubit.state.times.length, 2);

        // Weekly -> weeklyOnce -> weeklyThreeTimes -> 3 weekdays
        cubit.changeFrequency(ReminderFrequency.weekly);
        expect(cubit.state.cadence, ReminderCadence.weeklyOnce);
        expect(cubit.state.weekdays.length, 1);

        cubit.changeTimesPerPeriod(2);
        expect(cubit.state.cadence, ReminderCadence.weeklyTwice);
        expect(cubit.state.weekdays.length, 2);

        cubit.changeTimesPerPeriod(3);
        expect(cubit.state.cadence, ReminderCadence.weeklyThreeTimes);
        expect(cubit.state.weekdays.length, 3);

        await cubit.save(
          showTranslation: true,
          channelName: 'Idiom Reminders',
          channelDescription: 'Desc',
        );

        expect(cubit.state.feedback, ReminderFeedback.saved);
        expect(remindersRepo.applyCount, 1);
        expect(remindersRepo.savedSettings.categoryId, 2);
        expect(
          remindersRepo.savedSettings.cadence,
          ReminderCadence.weeklyThreeTimes,
        );
      },
    );

    test('rejects identical times when dailyTwice is selected', () async {
      cubit.selectCategory(2);
      cubit.setEnabled(true);
      cubit.changeTimesPerPeriod(2);
      cubit.updateTimeAt(0, const ReminderTime(hour: 9, minute: 0));
      cubit.updateTimeAt(1, const ReminderTime(hour: 9, minute: 0));

      await cubit.save(
        showTranslation: true,
        channelName: 'Idiom Reminders',
        channelDescription: 'Desc',
      );

      expect(cubit.state.feedback, ReminderFeedback.duplicateTimes);
      expect(remindersRepo.applyCount, 0);
    });

    test('reverts isEnabled when permission is denied', () async {
      remindersRepo.forcedOutcome = ReminderScheduleOutcome.permissionDenied;
      cubit.selectCategory(2);
      cubit.setEnabled(true);

      await cubit.save(
        showTranslation: true,
        channelName: 'Idiom Reminders',
        channelDescription: 'Desc',
      );

      expect(cubit.state.feedback, ReminderFeedback.permissionDenied);
      expect(cubit.state.isEnabled, isFalse);
    });

    test(
      'debounces rapid option edits into one silent save and flushes on demand',
      () async {
        cubit.setEnabled(true);
        cubit.changeFrequency(ReminderFrequency.weekly);
        cubit.scheduleDebouncedSync(
          showTranslation: true,
          channelName: 'Idiom Reminders',
          channelDescription: 'Desc',
        );
        cubit.changeTimesPerPeriod(3);
        cubit.scheduleDebouncedSync(
          showTranslation: true,
          channelName: 'Idiom Reminders',
          channelDescription: 'Desc',
        );

        expect(cubit.state.isSyncPending, isTrue);
        expect(remindersRepo.applyCount, 0);

        await cubit.flushPendingSave();
        expect(cubit.state.isSyncPending, isFalse);
        expect(cubit.state.notifyFeedback, isFalse);
        expect(remindersRepo.applyCount, 1);
        expect(
          remindersRepo.savedSettings.cadence,
          ReminderCadence.weeklyThreeTimes,
        );
      },
    );
  });

  group('ReminderPage widget', () {
    testWidgets(
      'hides save button, disables options until enabled, allows all-content reminders, and debounces edits silently',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await sl.reset();
        SharedPreferences.setMockInitialValues({});
        await initDependencies();

        final settingsCubit = sl<SettingsCubit>();
        addTearDown(settingsCubit.close);

        final remindersRepo = _FakeRemindersRepository();
        final cubit = ReminderCubit(
          getSettings: GetReminderSettingsUseCase(remindersRepo),
          saveAndSchedule: SaveAndScheduleReminderUseCase(remindersRepo),
          watchCategories: WatchCategoriesUseCase(
            _FakeContentRepository(testCategories),
          ),
        )..load();
        addTearDown(cubit.close);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<SettingsCubit>.value(value: settingsCubit),
              BlocProvider<ReminderCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              navigatorKey: AppNavigator.key,
              theme: const MaterialTheme().light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ReminderPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Learning Reminder'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ReminderFilterCard),
            matching: find.text('All'),
          ),
          findsOneWidget,
        );

        // Save button is completely removed.
        expect(find.text('Save Reminder'), findsNothing);
        expect(find.byType(MyExpansionTile), findsNWidgets(2));

        // All options are disabled while switch is off.
        final filterCardBefore = tester.widget<ReminderFilterCard>(
          find.byType(ReminderFilterCard),
        );
        expect(filterCardBefore.enabled, isFalse);
        for (final tile in tester.widgetList<MyExpansionTile>(
          find.byType(MyExpansionTile),
        )) {
          expect(tile.enabled, isFalse);
        }
        final timeTile = tester.widget<MyListTile>(
          find.ancestor(
            of: find.text('Reminder Time'),
            matching: find.byType(MyListTile),
          ),
        );
        expect(timeTile.enabled, isFalse);
        expect(timeTile.subtitle, isNotNull);
        expect(timeTile.trailing, isNull);

        // Tapping disabled options does not open sheets/pickers.
        await tester.tap(find.text('Filters'));
        await tester.pumpAndSettle();
        expect(find.byType(ContentFilterSheet), findsNothing);

        await tester.tap(find.text('Reminder Time'));
        await tester.pumpAndSettle();
        expect(find.text('Ok'), findsNothing);

        // Toggling switch ON with no filters immediately schedules all content (no forced sheet).
        await tester.tap(find.text('Enable Reminder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byType(ContentFilterSheet), findsNothing);
        expect(remindersRepo.applyCount, 1);
        expect(remindersRepo.savedSettings.isEnabled, isTrue);
        expect(remindersRepo.savedSettings.hasFilters, isFalse);
        expect(find.text('Active'), findsOneWidget);

        // Verify top toast appears for explicit switch toggle.
        final toast = tester.widget<MyToast>(find.byType(MyToast));
        expect(toast.position, ToastPosition.top);
        final toastPositioned = tester.widget<Positioned>(
          find.descendant(
            of: find.byType(MyToast),
            matching: find.byType(Positioned),
          ),
        );
        expect(toastPositioned.top, isNotNull);
        expect(toastPositioned.bottom, isNull);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Options are now enabled.
        expect(
          tester
              .widget<ReminderFilterCard>(find.byType(ReminderFilterCard))
              .enabled,
          isTrue,
        );

        // Filters remain optional: user can open Filters sheet and pick Slang + Emotions.
        await tester.tap(find.text('Filters'));
        await tester.pumpAndSettle();
        expect(find.byType(ContentFilterSheet), findsOneWidget);
        await tester.tap(find.text('Slang'));
        await tester.tap(find.text('Emotions'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Apply'));
        await tester.pump();
        expect(
          find.descendant(
            of: find.byType(ReminderFilterCard),
            matching: find.text('Slang • Emotions'),
          ),
          findsOneWidget,
        );
        expect(find.text('Updating...'), findsOneWidget);
        expect(remindersRepo.applyCount, 1);

        // After 350ms debounce, it syncs silently without popping a toast.
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(remindersRepo.applyCount, 2);
        expect(remindersRepo.savedSettings.categoryId, 5);
        expect(remindersRepo.savedSettings.type, ContentType.slang);
        expect(find.byType(MyToast), findsNothing);
        expect(find.text('Active'), findsOneWidget);

        // Expand both cards first, then tap rapidly so edits coalesce into one silent sync.
        await tester.ensureVisible(find.text('Times per Day'));
        await tester.tap(find.text('Times per Day'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Repeat'));
        await tester.tap(find.text('Repeat'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Twice'));
        await tester.tap(find.text('Twice'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('First Reminder'), findsOneWidget);
        expect(find.text('Second Reminder'), findsOneWidget);

        await tester.ensureVisible(find.text('Weekly'));
        await tester.tap(find.text('Weekly'));
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Times per Week'), findsOneWidget);
        await tester.ensureVisible(find.text('3 Times'));
        await tester.tap(find.text('3 Times'));
        await tester.pump(const Duration(milliseconds: 50));
        expect(remindersRepo.applyCount, 2);

        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(remindersRepo.applyCount, 3);
        expect(
          remindersRepo.savedSettings.cadence,
          ReminderCadence.weeklyThreeTimes,
        );
        expect(find.byType(MyToast), findsNothing);

        // Deselecting a weekday shows inline warning without saving or toasting.
        await tester.ensureVisible(find.text('Mon'));
        await tester.tap(find.text('Mon'));
        await tester.pumpAndSettle();
        expect(find.text('Select 3 days (2/3)'), findsOneWidget);
        expect(
          find.text('Please select 3 days for your weekly schedule'),
          findsOneWidget,
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(remindersRepo.applyCount, 3);
        expect(find.byType(MyToast), findsNothing);

        // Selecting replacement weekday schedules silently after debounce.
        await tester.tap(find.text('Tue'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.text('Select 3 days (3/3)'), findsOneWidget);
        expect(remindersRepo.applyCount, 4);
        expect(remindersRepo.savedSettings.weekdays, [2, 3, 5]);
        expect(find.byType(MyToast), findsNothing);

        // Updating time via picker schedules silently after debounce.
        await tester.ensureVisible(find.text('Reminder Time'));
        await tester.tap(find.text('Reminder Time'));
        await tester.pumpAndSettle();
        expect(find.text('Ok'), findsOneWidget);
        await tester.drag(
          find.byType(CupertinoPicker).first,
          const Offset(0, -64),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ok'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(remindersRepo.applyCount, 5);
        expect(
          remindersRepo.savedSettings.times.first,
          isNot(const ReminderTime(hour: 9, minute: 0)),
        );
        expect(find.byType(MyToast), findsNothing);

        // Toggling switch off cancels reminders, preserves setup, and disables options.
        await tester.drag(find.byType(ListView), const Offset(0, 500));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Enable Reminder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(remindersRepo.applyCount, 6);
        expect(remindersRepo.savedSettings.isEnabled, isFalse);
        expect(remindersRepo.savedSettings.categoryId, 5);
        expect(
          tester
              .widget<ReminderFilterCard>(find.byType(ReminderFilterCard))
              .enabled,
          isFalse,
        );

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );

    testWidgets('flushes pending debounced sync before popping on back press', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await sl.reset();
      SharedPreferences.setMockInitialValues({});
      await initDependencies();

      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);

      final remindersRepo = _FakeRemindersRepository()
        ..savedSettings = const ReminderSettings(isEnabled: true);
      final cubit = ReminderCubit(
        getSettings: GetReminderSettingsUseCase(remindersRepo),
        saveAndSchedule: SaveAndScheduleReminderUseCase(remindersRepo),
        watchCategories: WatchCategoriesUseCase(
          _FakeContentRepository(testCategories),
        ),
      )..load();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<ReminderCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ReminderPage(),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Times per Day'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Twice'));
      await tester.pump();
      expect(cubit.state.isSyncPending, isTrue);
      expect(remindersRepo.applyCount, 0);

      // Press back immediately before 350ms debounce completes.
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(remindersRepo.applyCount, 1);
      expect(remindersRepo.savedSettings.cadence, ReminderCadence.dailyTwice);
      expect(find.text('Open'), findsOneWidget);
    });
  });
}
