import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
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
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_segment_button.dart';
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
      'requires choosing a category before saving enabled reminder',
      () async {
        cubit.setEnabled(true);
        await cubit.save(
          showTranslation: true,
          channelName: 'Idiom Reminders',
          channelDescription: 'Desc',
        );

        expect(cubit.state.filtersError, isTrue);
        expect(cubit.state.feedback, ReminderFeedback.filtersRequired);
        expect(remindersRepo.applyCount, 0);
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
  });

  group('ReminderPage widget', () {
    testWidgets(
      'requires category, opens category picker without All, and configures daily/weekly options',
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
          find.text('Choose at least one filter (Required)'),
          findsOneWidget,
        );

        // Save button is disabled until the reminder switch is enabled.
        final saveButtonBeforeEnable = tester.widget<MyButton>(
          find.ancestor(
            of: find.text('Save Reminder'),
            matching: find.byType(MyButton),
          ),
        );
        expect(saveButtonBeforeEnable.isDisabled, isTrue);
        await tester.tap(find.text('Save Reminder'));
        await tester.pump();
        expect(remindersRepo.applyCount, 0);
        expect(find.byType(MySegmentButton<ReminderFrequency>), findsNothing);
        expect(find.byType(MySegmentButton<int>), findsNothing);
        expect(find.byType(MyExpansionTile), findsNWidgets(2));

        // Save button has only text (no check icon).
        expect(
          find.descendant(
            of: find.byType(MyButton),
            matching: find.byIcon(AppIcons.check),
          ),
          findsNothing,
        );

        // Reminder time is rendered as MyListTile subtitle instead of a trailing chip.
        final timeTile = tester.widget<MyListTile>(
          find.ancestor(
            of: find.text('Reminder Time'),
            matching: find.byType(MyListTile),
          ),
        );
        expect(timeTile.subtitle, isNotNull);
        expect(timeTile.trailing, isNull);

        // Enable switch opens filter picker automatically when no filters are chosen.
        await tester.tap(find.text('Enable Reminder'));
        await tester.pumpAndSettle();

        expect(find.byType(ContentFilterSheet), findsOneWidget);
        expect(find.text('Type'), findsOneWidget);
        expect(find.text('Region'), findsOneWidget);
        expect(find.text('Business'), findsOneWidget);
        expect(find.text('Emotions'), findsOneWidget);

        await tester.tap(find.text('Slang'));
        await tester.tap(find.text('Emotions'));
        await tester.pumpAndSettle();
        // Filters stay pending until Apply is tapped.
        expect(
          find.descendant(
            of: find.byType(ReminderFilterCard),
            matching: find.text('Slang • Emotions'),
          ),
          findsNothing,
        );
        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(ReminderFilterCard),
            matching: find.text('Slang • Emotions'),
          ),
          findsOneWidget,
        );

        // Expand Times per Day and switch to Daily Twice -> shows First Reminder & Second Reminder
        await tester.ensureVisible(find.text('Times per Day'));
        await tester.tap(find.text('Times per Day'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Twice'));
        await tester.tap(find.text('Twice'));
        await tester.pumpAndSettle();
        expect(find.text('First Reminder'), findsOneWidget);
        expect(find.text('Second Reminder'), findsOneWidget);

        // Expand Repeat and switch to Weekly -> Times per Week stays expanded and shows 3 Times
        await tester.ensureVisible(find.text('Repeat'));
        await tester.tap(find.text('Repeat'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Weekly'));
        await tester.tap(find.text('Weekly'));
        await tester.pumpAndSettle();

        expect(find.text('Times per Week'), findsOneWidget);
        expect(find.text('3 Times'), findsOneWidget);
        await tester.ensureVisible(find.text('3 Times'));
        await tester.tap(find.text('3 Times'));
        await tester.pumpAndSettle();
        expect(find.text('Select 3 days (3/3)'), findsOneWidget);

        // Save reminder and verify top toast appears.
        await tester.tap(find.text('Save Reminder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(remindersRepo.applyCount, 1);
        expect(remindersRepo.savedSettings.categoryId, 5);
        expect(remindersRepo.savedSettings.type, ContentType.slang);
        expect(
          remindersRepo.savedSettings.cadence,
          ReminderCadence.weeklyThreeTimes,
        );
        expect(remindersRepo.savedSettings.isEnabled, isTrue);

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

        // Advance past ToastHelper auto-dismiss duration so no pending timers remain.
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();

        // Toggling switch off disables Save Reminder and cancels active reminders.
        await tester.drag(find.byType(ListView), const Offset(0, 500));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Enable Reminder'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        final saveButtonAfterDisable = tester.widget<MyButton>(
          find.ancestor(
            of: find.text('Save Reminder'),
            matching: find.byType(MyButton),
          ),
        );
        expect(saveButtonAfterDisable.isDisabled, isTrue);
        expect(remindersRepo.applyCount, 2);
        expect(remindersRepo.savedSettings.isEnabled, isFalse);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );
  });
}
