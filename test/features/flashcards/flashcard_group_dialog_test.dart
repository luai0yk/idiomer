import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_group_dialog.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/presentation/widgets/select_category_sheet.dart';
import 'package:idiomer/shared/widgets/tiles/my_checkbox_tile.dart';

void main() {
  const categories = [
    CategoryEntity(
      id: 'daily_life',
      displayOrder: 1,
      englishName: 'Daily Life',
      arabicName: 'الحياة اليومية',
    ),
    CategoryEntity(
      id: 'business',
      displayOrder: 2,
      englishName: 'Business',
      arabicName: 'الأعمال',
    ),
  ];

  Widget wrapWithApp(Widget child) {
    return MaterialApp(
      navigatorKey: AppNavigator.key,
      theme: const MaterialTheme().light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  testWidgets('FlashcardGroupDialog.showRename displays rename icon', (
    tester,
  ) async {
    String? renamedValue;

    await tester.pumpWidget(
      wrapWithApp(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => FlashcardGroupDialog.showRename(
              context: context,
              currentName: 'Old Name',
              onRename: (name) async => renamedValue = name,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byIcon(AppIcons.edit), findsOneWidget);
    expect(find.byType(MyCheckboxTile), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'New Name');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(renamedValue, 'New Name');
  });

  testWidgets(
    'FlashcardGroupDialog.showCreate supports fill with 8 idioms checkbox and category selection',
    (tester) async {
      String? createdName;
      bool? filled;
      String? pickedCategoryId;

      await tester.pumpWidget(
        wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => FlashcardGroupDialog.showCreate(
                context: context,
                categories: categories,
                onCreate: (name, {fillWithIdioms = false, categoryId}) async {
                  createdName = name;
                  filled = fillWithIdioms;
                  pickedCategoryId = categoryId;
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byIcon(AppIcons.flashcards), findsOneWidget);
      expect(find.byType(MyCheckboxTile), findsOneWidget);
      expect(find.text('Fill with 8 idioms'), findsOneWidget);
      expect(find.byIcon(AppIcons.category), findsNothing);

      await tester.enterText(find.byType(TextFormField), 'Business Deck');
      await tester.tap(find.byType(MyCheckboxTile));
      await tester.pumpAndSettle();

      // Category selector appears with "All" selected by default.
      expect(find.byIcon(AppIcons.category), findsOneWidget);
      expect(find.text('All'), findsOneWidget);

      await tester.ensureVisible(find.text('Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Category'));
      await tester.pumpAndSettle();

      expect(find.byType(SelectCategorySheet), findsOneWidget);
      await tester.tap(find.text('Business'));
      await tester.pumpAndSettle();

      expect(find.byType(SelectCategorySheet), findsNothing);
      expect(find.text('Business'), findsOneWidget);

      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(createdName, 'Business Deck');
      expect(filled, isTrue);
      expect(pickedCategoryId, 'business');
    },
  );
}
