import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_group_dialog.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/shared/widgets/content/content_filter_sheet.dart';
import 'package:idiomer/shared/widgets/tiles/my_checkbox_tile.dart';

void main() {
  const categories = [
    CategoryEntity(
      id: 1,
      displayOrder: 1,
      englishName: 'Daily Life',
      arabicName: 'الحياة اليومية',
    ),
    CategoryEntity(
      id: 2,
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
      int? pickedCategoryId;
      ContentType? pickedType;
      ContentRegion? pickedRegion;

      await tester.pumpWidget(
        wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => FlashcardGroupDialog.showCreate(
                context: context,
                categories: categories,
                onCreate:
                    (
                      name, {
                      fillWithContent = false,
                      categoryId,
                      type,
                      region,
                    }) async {
                      createdName = name;
                      filled = fillWithContent;
                      pickedCategoryId = categoryId;
                      pickedType = type;
                      pickedRegion = region;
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
      expect(find.text('Fill with 8 cards'), findsOneWidget);
      expect(find.byIcon(AppIcons.filter), findsNothing);

      await tester.enterText(find.byType(TextFormField), 'Business Deck');
      await tester.tap(find.byType(MyCheckboxTile));
      await tester.pumpAndSettle();

      // Filter selector appears with "All" selected by default.
      expect(find.byIcon(AppIcons.filter), findsOneWidget);
      expect(find.text('All'), findsOneWidget);

      await tester.ensureVisible(find.text('Filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Filters'));
      await tester.pumpAndSettle();

      expect(find.byType(ContentFilterSheet), findsOneWidget);
      await tester.tap(find.text('Slang'));
      await tester.tap(find.text('US'));
      await tester.tap(find.text('Business'));
      await tester.pumpAndSettle();
      // Filters are not applied until Apply is tapped.
      expect(find.text('Slang • US • Business'), findsNothing);
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(find.byType(ContentFilterSheet), findsNothing);
      expect(find.text('Slang • US • Business'), findsOneWidget);

      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(createdName, 'Business Deck');
      expect(filled, isTrue);
      expect(pickedCategoryId, 2);
      expect(pickedType, ContentType.slang);
      expect(pickedRegion, ContentRegion.us);
    },
  );
}
