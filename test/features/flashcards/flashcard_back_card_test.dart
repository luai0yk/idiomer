import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_back_card.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_detail_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

Widget _buildTestHarness(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    theme: const MaterialTheme().light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SizedBox(
        width: 360,
        height: 480,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'FlashcardBackCard renders category pill, idiom, translation, meaning, and example panels',
    (tester) async {
      const card = IdiomDetailEntity(
        id: 1,
        englishText: 'Bite the bullet',
        arabicText: 'تقبّل الأمر الصعب',
        isFavorite: false,
        categories: [
          CategoryEntity(
            id: 'courage',
            displayOrder: 1,
            englishName: 'Courage',
            arabicName: 'الشجاعة',
          ),
        ],
        definitions: [
          IdiomDefinitionEntity(
            id: 1,
            displayOrder: 1,
            englishMeaning: 'To face a **difficult** situation bravely.',
            arabicMeaning: 'مواجهة موقف صعب **بشجاعة**.',
          ),
        ],
        examples: [
          IdiomExampleEntity(
            id: 1,
            displayOrder: 1,
            englishSentence:
                'We had to **bite the bullet** and cut our marketing budget.',
            arabicSentence: 'كان علينا أن **نتحمّل المشقة** ونخفض الميزانية.',
          ),
        ],
      );

      await tester.pumpWidget(
        _buildTestHarness(const FlashcardBackCard(card: card)),
      );

      expect(find.text('Courage'), findsOneWidget);
      expect(find.text('Bite the bullet'), findsOneWidget);
      expect(find.text('تقبّل الأمر الصعب'), findsOneWidget);
      expect(find.text('Meaning'), findsOneWidget);
      expect(find.text('Example'), findsOneWidget);
      expect(
        find.text('To face a difficult situation bravely.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('مواجهة موقف صعب بشجاعة.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text(
          '"We had to bite the bullet and cut our marketing budget."',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'كان علينا أن نتحمّل المشقة ونخفض الميزانية.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.textContaining('**', findRichText: true), findsNothing);

      final englishWidget = tester.widget<Text>(find.text('Bite the bullet'));
      final arabicWidget = tester.widget<Text>(find.text('تقبّل الأمر الصعب'));
      expect(
        englishWidget.style!.fontSize!,
        greaterThan(arabicWidget.style!.fontSize!),
      );

      final badgeCard = tester.widget<MyCard>(
        find
            .ancestor(of: find.text('Courage'), matching: find.byType(MyCard))
            .first,
      );
      expect(badgeCard.borderColor, isNull);

      expect(find.byIcon(AppIcons.info), findsNothing);
      expect(find.byIcon(AppIcons.text), findsNothing);

      final cardRect = tester.getRect(find.byType(FlashcardBackCard));
      final scrollRect = tester.getRect(find.byType(SingleChildScrollView));
      final badgeRect = tester.getRect(find.text('Courage'));
      final meaningWatermarkRect = tester.getRect(find.text('Meaning'));
      final exampleWatermarkRect = tester.getRect(find.text('Example'));
      expect(exampleWatermarkRect.top, greaterThan(meaningWatermarkRect.bottom));
      expect(badgeRect.top, greaterThanOrEqualTo(scrollRect.bottom));
      expect(
        badgeRect.left - cardRect.left,
        lessThan(cardRect.right - badgeRect.right),
      );

      final meaningWatermark = tester.widget<Text>(find.text('Meaning'));
      final exampleWatermark = tester.widget<Text>(find.text('Example'));
      expect(meaningWatermark.style!.fontSize, greaterThan(30));
      expect(meaningWatermark.style!.color!.a, lessThan(0.15));
      expect(exampleWatermark.style!.fontSize, greaterThan(30));
      expect(exampleWatermark.style!.color!.a, lessThan(0.15));

      TextStyle richBaseStyle(String text) {
        final rootSpan =
            tester.widget<RichText>(find.text(text, findRichText: true)).text
                as TextSpan;
        return rootSpan.children!.first.style!;
      }

      final enMeaningStyle = richBaseStyle(
        'To face a difficult situation bravely.',
      );
      final arMeaningStyle = richBaseStyle('مواجهة موقف صعب بشجاعة.');
      final enExampleStyle = richBaseStyle(
        '"We had to bite the bullet and cut our marketing budget."',
      );
      final arExampleStyle = richBaseStyle(
        'كان علينا أن نتحمّل المشقة ونخفض الميزانية.',
      );

      expect(arMeaningStyle.fontSize, lessThan(enMeaningStyle.fontSize!));
      expect(arExampleStyle.fontSize, lessThan(enExampleStyle.fontSize!));
      expect(arMeaningStyle.fontSize, arExampleStyle.fontSize);
      expect(arMeaningStyle.height, 1.4);
      expect(arExampleStyle.height, 1.4);
    },
  );

  testWidgets('FlashcardBackCard omits optional sections cleanly when empty', (
    tester,
  ) async {
    const card = IdiomDetailEntity(
      id: 2,
      englishText: 'Break the ice',
      arabicText: '',
      isFavorite: false,
      categories: [],
      definitions: [],
      examples: [],
    );

    await tester.pumpWidget(
      _buildTestHarness(const FlashcardBackCard(card: card)),
    );

    expect(find.text('Break the ice'), findsOneWidget);
    expect(find.text('Meaning'), findsNothing);
    expect(find.text('Example'), findsNothing);
  });

  testWidgets(
    'FlashcardBackCard places speak buttons at LTR start of English text and localizes watermarks in Arabic',
    (tester) async {
      const card = IdiomDetailEntity(
        id: 3,
        englishText: 'Break the ice',
        arabicText: 'يكسر الجمود',
        isFavorite: false,
        categories: [],
        definitions: [
          IdiomDefinitionEntity(
            id: 10,
            displayOrder: 1,
            englishMeaning: 'To ease tension in a **new** group.',
            arabicMeaning: 'تخفيف التوتر في مجموعة **جديدة**.',
          ),
        ],
        examples: [
          IdiomExampleEntity(
            id: 20,
            displayOrder: 1,
            englishSentence: 'She told a joke to **break the ice**.',
            arabicSentence: 'روت نكتة **لكسر الجمود**.',
          ),
        ],
      );

      final spoken = <(String, String)>[];

      await tester.pumpWidget(
        _buildTestHarness(
          FlashcardBackCard(
            card: card,
            onSpeak: (text, id) => spoken.add((text, id)),
          ),
          locale: const Locale('ar'),
        ),
      );

      expect(find.text('المعنى'), findsOneWidget);
      expect(find.text('مثال'), findsOneWidget);

      final speakIcons = find.byIcon(AppIcons.volume);
      expect(speakIcons, findsNWidgets(3));

      final meaningSpeakRect = tester.getRect(speakIcons.at(1));
      final meaningTextRect = tester.getRect(
        find.text('To ease tension in a new group.', findRichText: true),
      );
      expect(meaningSpeakRect.right, lessThanOrEqualTo(meaningTextRect.left));

      final exampleSpeakButton = speakIcons.at(2);
      await tester.ensureVisible(exampleSpeakButton);
      await tester.pumpAndSettle();

      final exampleSpeakRect = tester.getRect(exampleSpeakButton);
      final exampleTextRect = tester.getRect(
        find.text('"She told a joke to break the ice."', findRichText: true),
      );
      expect(exampleSpeakRect.right, lessThanOrEqualTo(exampleTextRect.left));

      await tester.tap(speakIcons.at(1));
      await tester.tap(exampleSpeakButton);
      expect(spoken, [
        (
          'To ease tension in a **new** group.',
          FlashcardBackCard.meaningUtteranceId(3, 10),
        ),
        (
          'She told a joke to **break the ice**.',
          FlashcardBackCard.exampleUtteranceId(3, 20),
        ),
      ]);
    },
  );

  testWidgets(
    'FlashcardBackCard shows copy buttons for idiom, meaning, and example with markers stripped',
    (tester) async {
      const card = IdiomDetailEntity(
        id: 4,
        englishText: 'Break the ice',
        arabicText: 'يكسر الجمود',
        isFavorite: false,
        categories: [],
        definitions: [
          IdiomDefinitionEntity(
            id: 11,
            displayOrder: 1,
            englishMeaning: 'To ease tension in a **new** group.',
            arabicMeaning: 'تخفيف التوتر في مجموعة **جديدة**.',
          ),
        ],
        examples: [
          IdiomExampleEntity(
            id: 21,
            displayOrder: 1,
            englishSentence: 'She told a joke to **break the ice**.',
            arabicSentence: 'روت نكتة **لكسر الجمود**.',
          ),
        ],
      );

      final copied = <String>[];

      await tester.pumpWidget(
        _buildTestHarness(
          FlashcardBackCard(
            card: card,
            onCopy: copied.add,
          ),
        ),
      );

      final copyButtons = find.byIcon(AppIcons.copy);
      expect(copyButtons, findsNWidgets(3));

      await tester.tap(copyButtons.at(0));
      await tester.tap(copyButtons.at(1));

      await tester.ensureVisible(copyButtons.at(2));
      await tester.pumpAndSettle();
      await tester.tap(copyButtons.at(2));

      expect(copied, [
        'Break the ice\nيكسر الجمود',
        'To ease tension in a new group.\nتخفيف التوتر في مجموعة جديدة.',
        'She told a joke to break the ice.\nروت نكتة لكسر الجمود.',
      ]);
    },
  );
}
