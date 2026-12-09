import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_cubit.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_state.dart';
import 'package:idiomer/features/content/presentation/pages/content_detail_page.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_assignment_result.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_category_picker_sheet.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SaveCall {
  final String groupName;
  final int? categoryId;

  const _SaveCall({required this.groupName, required this.categoryId});
}

class _FakeContentDetailCubit extends Cubit<ContentDetailState>
    implements ContentDetailCubit {
  final List<_SaveCall> saveCalls = [];

  _FakeContentDetailCubit(super.initialState);

  @override
  Future<void> watchContent(int contentId) async {}

  @override
  Future<FlashcardAssignmentResult?> saveToDefaultFlashcardGroup({
    required String groupName,
    int? categoryId,
  }) async {
    saveCalls.add(_SaveCall(groupName: groupName, categoryId: categoryId));
    final now = DateTime(2026, 1, 1);
    return FlashcardAssignmentResult(
      group: FlashcardGroupEntity(
        id: 10,
        name: groupName,
        categoryId: categoryId,
        contentCount: 1,
        createdAt: now,
        updatedAt: now,
      ),
      wasAdded: true,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const businessCategory = CategoryEntity(
    id: 1,
    displayOrder: 1,
    englishName: 'Business',
    arabicName: 'الأعمال',
  );
  const workCategory = CategoryEntity(
    id: 2,
    displayOrder: 2,
    englishName: 'Work',
    arabicName: 'العمل',
  );

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await initDependencies();
  });

  Widget buildPage({
    required SettingsCubit settingsCubit,
    required ContentDetailCubit detailCubit,
    Locale? locale,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
        BlocProvider<ContentDetailCubit>.value(value: detailCubit),
      ],
      child: MaterialApp(
        navigatorKey: AppNavigator.key,
        locale: locale,
        theme: const MaterialTheme().light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ContentDetailPage(contentId: 1),
      ),
    );
  }

  ContentDetailEntity makeDetail(List<CategoryEntity> categories) {
    return ContentDetailEntity(
      id: 1,
      englishText: 'Touch base',
      arabicText: 'التواصل سريعاً',
      definitions: const [],
      examples: const [],
      categories: categories,
      isFavorite: false,
    );
  }

  testWidgets('saves directly to General when item has no categories', (
    tester,
  ) async {
    final settingsCubit = sl<SettingsCubit>();
    addTearDown(settingsCubit.close);
    final detailCubit = _FakeContentDetailCubit(
      ContentDetailState(
        status: ContentDetailStatus.loaded,
        content: makeDetail(const []),
      ),
    );
    addTearDown(detailCubit.close);

    await tester.pumpWidget(
      buildPage(settingsCubit: settingsCubit, detailCubit: detailCubit),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(AppIcons.flashcards));
    await tester.pumpAndSettle();

    expect(find.byType(FlashcardCategoryPickerSheet), findsNothing);
    expect(detailCubit.saveCalls.length, 1);
    expect(detailCubit.saveCalls.single.groupName, 'General');
    expect(detailCubit.saveCalls.single.categoryId, isNull);
    expect(find.text('Saved to "General"'), findsOneWidget);
  });

  testWidgets(
    'saves directly to the category when idiom has exactly one category',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      final detailCubit = _FakeContentDetailCubit(
        ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: makeDetail(const [businessCategory]),
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        buildPage(settingsCubit: settingsCubit, detailCubit: detailCubit),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(AppIcons.flashcards));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardCategoryPickerSheet), findsNothing);
      expect(detailCubit.saveCalls.length, 1);
      expect(detailCubit.saveCalls.single.groupName, 'Business');
      expect(detailCubit.saveCalls.single.categoryId, 1);
      expect(find.text('Saved to "Business"'), findsOneWidget);
    },
  );

  testWidgets(
    'opens category picker when idiom belongs to multiple categories and saves to picked category',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      final now = DateTime(2026, 1, 1);
      final detailCubit = _FakeContentDetailCubit(
        ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: makeDetail(const [businessCategory, workCategory]),
          allFlashcardGroups: [
            FlashcardGroupEntity(
              id: 5,
              name: 'Business',
              categoryId: 1,
              contentCount: 3,
              createdAt: now,
              updatedAt: now,
            ),
          ],
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        buildPage(settingsCubit: settingsCubit, detailCubit: detailCubit),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(AppIcons.flashcards));
      await tester.pumpAndSettle();

      // Does not save directly to the first category.
      expect(detailCubit.saveCalls, isEmpty);

      final sheetFinder = find.byType(FlashcardCategoryPickerSheet);
      expect(sheetFinder, findsOneWidget);
      expect(
        find.descendant(of: sheetFinder, matching: find.text('Business')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheetFinder, matching: find.text('3 Flashcards')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheetFinder, matching: find.text('Work')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheetFinder, matching: find.text('New Group')),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(of: sheetFinder, matching: find.text('Work')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardCategoryPickerSheet), findsNothing);
      expect(detailCubit.saveCalls.length, 1);
      expect(detailCubit.saveCalls.single.groupName, 'Work');
      expect(detailCubit.saveCalls.single.categoryId, 2);
      expect(find.text('Saved to "Work"'), findsOneWidget);
    },
  );

  testWidgets(
    'does not add idiom when multi-category picker sheet is dismissed',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      final detailCubit = _FakeContentDetailCubit(
        ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: makeDetail(const [businessCategory, workCategory]),
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        buildPage(settingsCubit: settingsCubit, detailCubit: detailCubit),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(AppIcons.flashcards));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardCategoryPickerSheet), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardCategoryPickerSheet), findsNothing);
      expect(detailCubit.saveCalls, isEmpty);
    },
  );

  testWidgets(
    'uses localized Arabic category names in picker when locale is Arabic',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      final detailCubit = _FakeContentDetailCubit(
        ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: makeDetail(const [businessCategory, workCategory]),
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        buildPage(
          settingsCubit: settingsCubit,
          detailCubit: detailCubit,
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(AppIcons.flashcards));
      await tester.pumpAndSettle();

      final sheetFinder = find.byType(FlashcardCategoryPickerSheet);
      expect(sheetFinder, findsOneWidget);
      expect(
        find.descendant(of: sheetFinder, matching: find.text('الأعمال')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheetFinder, matching: find.text('العمل')),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(of: sheetFinder, matching: find.text('العمل')),
      );
      await tester.pumpAndSettle();

      expect(detailCubit.saveCalls.length, 1);
      expect(detailCubit.saveCalls.single.groupName, 'العمل');
      expect(detailCubit.saveCalls.single.categoryId, 2);
    },
  );
}
