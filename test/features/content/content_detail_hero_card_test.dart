import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/presentation/widgets/content_detail_hero_card.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

void main() {
  testWidgets(
    'IdiomDetailHeroCard renders idiom, translation, categories without divider, and copy button',
    (tester) async {
      var copied = false;

      const content = ContentDetailEntity(
        id: 1,
        englishText: 'Spill the beans',
        arabicText: 'يفشي السر',
        categories: [
          CategoryEntity(
            id: 1,
            displayOrder: 1,
            englishName: 'Secrets',
            arabicName: 'الأسرار',
          ),
        ],
        definitions: [],
        examples: [],
        isFavorite: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ContentDetailHeroCard(
                content: content,
                onCopy: () => copied = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Spill the beans'), findsOneWidget);
      expect(find.text('يفشي السر'), findsOneWidget);
      expect(find.text('Secrets'), findsOneWidget);
      expect(find.text('Idioms / US • UK • AU'), findsOneWidget);
      expect(find.textContaining('Both'), findsNothing);
      expect(find.byType(Divider), findsNothing);
      expect(find.byIcon(AppIcons.quoteUp), findsOneWidget);
      expect(find.byIcon(AppIcons.quoteDown), findsOneWidget);

      final englishWidget = tester.widget<Text>(find.text('Spill the beans'));
      final arabicWidget = tester.widget<Text>(find.text('يفشي السر'));
      expect(englishWidget.textAlign, TextAlign.center);
      expect(arabicWidget.textAlign, TextAlign.center);
      expect(
        englishWidget.style!.fontSize!,
        greaterThan(arabicWidget.style!.fontSize!),
      );

      final chipCard = tester.widget<MyCard>(
        find
            .ancestor(of: find.text('Secrets'), matching: find.byType(MyCard))
            .first,
      );
      expect(chipCard.borderColor, isNull);

      await tester.tap(find.byIcon(AppIcons.copy));
      await tester.pump();
      expect(copied, isTrue);
    },
  );
}
