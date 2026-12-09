import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/home/presentation/widgets/daily_pick_card.dart';
import 'package:idiomer/shared/widgets/buttons/my_favorite_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

Widget _buildTestHarness(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  testWidgets(
    'IdiomOfTheDayCard renders idiom, category, and actions without example or meaning panel',
    (tester) async {
      var tapped = false;
      var favoriteToggled = false;

      const content = ContentDetailEntity(
        id: 1,
        englishText: 'Bite the bullet',
        arabicText: 'تقبّل الأمر الصعب',
        isFavorite: false,
        categories: [
          CategoryEntity(
            id: 1,
            displayOrder: 1,
            englishName: 'Courage',
            arabicName: 'الشجاعة',
          ),
        ],
        definitions: [
          ContentDefinitionEntity(
            id: 1,
            displayOrder: 1,
            englishMeaning: 'To face a difficult situation bravely.',
            arabicMeaning: 'مواجهة موقف صعب بشجاعة.',
          ),
        ],
        examples: [
          ContentExampleEntity(
            id: 1,
            displayOrder: 1,
            englishSentence:
                'We had to **bite the bullet** and cut our marketing budget.',
            arabicSentence: 'كان علينا أن **نتحمّل المشقة** ونخفض الميزانية.',
          ),
        ],
      );

      await tester.pumpWidget(
        _buildTestHarness(
          DailyPickCard(
            content: content,
            onTap: () => tapped = true,
            onToggleFavorite: () => favoriteToggled = true,
          ),
        ),
      );

      expect(find.text('Daily Pick'), findsOneWidget);
      final titleBadge = tester.widget<MyCard>(
        find
            .ancestor(
              of: find.text('Daily Pick'),
              matching: find.byType(MyCard),
            )
            .first,
      );
      final categoryBadge = tester.widget<MyCard>(
        find
            .ancestor(of: find.text('Courage'), matching: find.byType(MyCard))
            .first,
      );
      expect(titleBadge.borderColor, isNull);
      expect(titleBadge.color, categoryBadge.color);
      expect(titleBadge.padding, categoryBadge.padding);

      final favButton = tester.widget<MyFavoriteButton>(
        find.byType(MyFavoriteButton),
      );
      final cardContext = tester.element(find.byType(DailyPickCard));
      expect(favButton.iconSize, cardContext.iconS);
      expect(favButton.buttonSize, cardContext.setSize(24));

      expect(find.text('Bite the bullet'), findsOneWidget);
      expect(find.text('تقبّل الأمر الصعب'), findsOneWidget);
      expect(find.text('Example'), findsNothing);
      expect(find.text('Meaning'), findsNothing);
      expect(
        find.textContaining('cut our marketing budget', findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining('face a difficult situation', findRichText: true),
        findsNothing,
      );
      expect(find.text('Courage'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);

      await tester.tap(find.byType(MyFavoriteButton));
      await tester.pump();
      expect(favoriteToggled, isTrue);

      await tester.tap(find.text('Bite the bullet'));
      await tester.pump();
      expect(tapped, isTrue);
    },
  );

  testWidgets(
    'IdiomOfTheDayCard renders localized Arabic badge without panels',
    (tester) async {
      const content = ContentDetailEntity(
        id: 3,
        englishText: 'Break the ice',
        arabicText: 'يكسر الجمود',
        isFavorite: false,
        categories: [],
        definitions: [
          ContentDefinitionEntity(
            id: 1,
            displayOrder: 1,
            englishMeaning: 'To make people feel relaxed.',
            arabicMeaning: '',
          ),
        ],
        examples: [
          ContentExampleEntity(
            id: 1,
            displayOrder: 1,
            englishSentence: 'He told a joke to break the ice.',
            arabicSentence: '',
          ),
        ],
      );

      await tester.pumpWidget(
        _buildTestHarness(
          DailyPickCard(
            content: content,
            onTap: () {},
            onToggleFavorite: () {},
          ),
          locale: const Locale('ar'),
        ),
      );

      expect(find.text('اختيار اليوم'), findsOneWidget);
      expect(find.text('مثال'), findsNothing);
      expect(find.text('المعنى'), findsNothing);
    },
  );
}
