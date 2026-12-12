import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_assets.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/content/content_share_card.dart';
import 'package:idiomer/shared/widgets/images/my_image.dart';

void main() {
  testWidgets(
    'IdiomShareCard keeps header category at top, matches editorial styling, and shows footer',
    (tester) async {
      const content = ContentDetailEntity(
        id: 1,
        englishText: 'Break the ice',
        arabicText: 'يكسر الجمود',
        categories: [
          CategoryEntity(
            id: 1,
            displayOrder: 1,
            englishName: 'Social',
            arabicName: 'اجتماعي',
          ),
        ],
        definitions: [
          ContentDefinitionEntity(
            id: 1,
            displayOrder: 1,
            englishMeaning: 'To make people feel **more relaxed**.',
            arabicMeaning: 'جعل الناس يشعرون **بالراحة**.',
          ),
        ],
        examples: [
          ContentExampleEntity(
            id: 1,
            displayOrder: 1,
            englishSentence: 'He told a joke to **break the ice**.',
            arabicSentence: 'روى نكتة **لكسر الجمود**.',
          ),
        ],
        isFavorite: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: Center(child: ContentShareCard(content: content)),
          ),
        ),
      );

      expect(find.text('Idiomer'), findsNothing);
      final appLogo = tester.widget<MyImage>(find.byType(MyImage));
      expect(appLogo.assetImage, AppAssets.appIcon);
      expect(find.text('Social'), findsOneWidget);
      expect(find.text('Break the ice'), findsOneWidget);
      expect(find.text('يكسر الجمود'), findsOneWidget);
      expect(find.text('Shared via'), findsOneWidget);
      expect(find.text(AppConstants.appUrl), findsOneWidget);

      final englishWidget = tester.widget<Text>(find.text('Break the ice'));
      final arabicWidget = tester.widget<Text>(find.text('يكسر الجمود'));
      expect(englishWidget.textAlign, TextAlign.center);
      expect(arabicWidget.textAlign, TextAlign.center);
      expect(
        englishWidget.style!.fontSize!,
        greaterThan(arabicWidget.style!.fontSize!),
      );

      final categoryCard = tester.widget<MyCard>(
        find
            .ancestor(of: find.text('Social'), matching: find.byType(MyCard))
            .first,
      );
      expect(categoryCard.borderColor, isNull);

      final cardRect = tester.getRect(find.byType(ContentShareCard));
      final typePillRect = tester.getRect(find.text('Idioms / US-UK-AU'));
      final categoryRect = tester.getRect(find.text('Social'));
      final idiomRect = tester.getRect(find.text('Break the ice'));
      final footerRect = tester.getRect(find.text('Shared via'));
      final logoRect = tester.getRect(find.byType(MyImage));
      expect(typePillRect.left, lessThan(cardRect.center.dx));
      expect(categoryRect.bottom, lessThan(idiomRect.top));
      expect(footerRect.top, greaterThan(idiomRect.bottom));
      expect(logoRect.top, greaterThan(idiomRect.bottom));

      TextStyle richBaseStyle(String text) {
        final rootSpan =
            tester.widget<RichText>(find.text(text, findRichText: true)).text
                as TextSpan;
        return rootSpan.children!.first.style!;
      }

      final enMeaningStyle = richBaseStyle('To make people feel more relaxed.');
      final arMeaningStyle = richBaseStyle('جعل الناس يشعرون بالراحة.');
      final enExampleStyle = richBaseStyle(
        '"He told a joke to break the ice."',
      );
      final arExampleStyle = richBaseStyle('روى نكتة لكسر الجمود.');

      expect(find.byIcon(AppIcons.info), findsNothing);
      expect(find.byIcon(AppIcons.text), findsNothing);
      expect(find.text('Meaning'), findsOneWidget);
      expect(find.text('Example'), findsOneWidget);

      final meaningWatermark = tester.widget<Text>(find.text('Meaning'));
      final exampleWatermark = tester.widget<Text>(find.text('Example'));
      expect(meaningWatermark.style!.fontSize, greaterThan(30));
      expect(meaningWatermark.style!.color!.a, lessThan(0.15));
      expect(exampleWatermark.style!.fontSize, greaterThan(30));
      expect(exampleWatermark.style!.color!.a, lessThan(0.15));

      expect(arMeaningStyle.fontSize, lessThan(enMeaningStyle.fontSize!));
      expect(arExampleStyle.fontSize, lessThan(enExampleStyle.fontSize!));
      expect(arMeaningStyle.fontSize, arExampleStyle.fontSize);
      expect(arMeaningStyle.height, 1.4);
      expect(arExampleStyle.height, 1.4);
    },
  );

  testWidgets('IdiomShareCard renders localized Arabic watermarks', (
    tester,
  ) async {
    const content = ContentDetailEntity(
      id: 2,
      englishText: 'Break the ice',
      arabicText: 'يكسر الجمود',
      categories: [],
      definitions: [
        ContentDefinitionEntity(
          id: 1,
          displayOrder: 1,
          englishMeaning: 'To make people feel relaxed.',
          arabicMeaning: 'جعل الناس يشعرون بالراحة.',
        ),
      ],
      examples: [
        ContentExampleEntity(
          id: 1,
          displayOrder: 1,
          englishSentence: 'He told a joke to break the ice.',
          arabicSentence: 'روى نكتة لكسر الجمود.',
        ),
      ],
      isFavorite: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        theme: const MaterialTheme().light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: Center(child: ContentShareCard(content: content)),
        ),
      ),
    );

    expect(find.text('المعنى'), findsOneWidget);
    expect(find.text('مثال'), findsOneWidget);
    expect(find.byIcon(AppIcons.info), findsNothing);
    expect(find.byIcon(AppIcons.text), findsNothing);
  });
}
