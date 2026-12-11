import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/features/content/domain/entities/content_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/shared/widgets/content/content_card.dart';

void main() {
  testWidgets(
    'IdiomCard renders type/region below example with favorite icon on opposite side and never shows Both',
    (tester) async {
      var tapped = false;

      const content = ContentEntity(
        id: 1,
        englishText: 'Break a leg',
        arabicText: 'بالتوفيق',
        englishExample: 'Go out there and **break a leg** tonight!',
        type: ContentType.slang,
        region: ContentRegion.both,
        isFavorite: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ContentCard(content: content, onTap: () => tapped = true),
            ),
          ),
        ),
      );

      expect(find.text('Break a leg'), findsOneWidget);
      expect(find.text('بالتوفيق'), findsOneWidget);
      expect(find.text('Slang / US • UK • AU'), findsOneWidget);
      expect(find.textContaining('Both'), findsNothing);
      expect(find.byIcon(AppIcons.favoriteFilled), findsOneWidget);
      expect(find.byIcon(AppIcons.quoteUp), findsOneWidget);
      expect(
        find.text(
          '"Go out there and break a leg tonight!"',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.textContaining('**', findRichText: true), findsNothing);

      // Favorite icon sits below the example alongside the metadata row, not in the top title row.
      final titleY = tester.getTopLeft(find.text('Break a leg')).dy;
      final exampleY = tester.getBottomLeft(find.byIcon(AppIcons.quoteUp)).dy;
      final metadataTopLeft = tester.getTopLeft(
        find.text('Slang / US • UK • AU'),
      );
      final favTopLeft = tester.getTopLeft(
        find.byIcon(AppIcons.favoriteFilled),
      );
      expect(metadataTopLeft.dy, greaterThan(exampleY));
      expect(favTopLeft.dy, greaterThan(titleY));
      expect(favTopLeft.dx, greaterThan(metadataTopLeft.dx));

      await tester.tap(find.text('Break a leg'));
      await tester.pump();
      expect(tapped, isTrue);
    },
  );

  testWidgets(
    'IdiomCard omits example and favorite icon when absent and localizes idiom as مصطلح in Arabic',
    (tester) async {
      const content = ContentEntity(
        id: 2,
        englishText: 'Hit the sack',
        arabicText: 'يذهب للنوم',
        type: ContentType.idiom,
        region: ContentRegion.both,
        isFavorite: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ContentCard(content: content, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Hit the sack'), findsOneWidget);
      expect(find.text('مصطلحات / أمريكي • بريطاني • أسترالي'), findsOneWidget);
      expect(find.byIcon(AppIcons.favoriteFilled), findsNothing);
      expect(find.byIcon(AppIcons.flashcardsFilled), findsNothing);
      expect(find.byIcon(AppIcons.quoteUp), findsNothing);
    },
  );

  testWidgets(
    'IdiomCard shows small flashcard icon alongside favorite icon when added to a flashcard group',
    (tester) async {
      const content = ContentEntity(
        id: 3,
        englishText: 'Piece of cake',
        arabicText: 'سهل جداً',
        type: ContentType.idiom,
        region: ContentRegion.us,
        isFavorite: true,
        isInFlashcards: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ContentCard(content: content, onTap: () {}),
          ),
        ),
      );

      expect(find.byIcon(AppIcons.flashcardsFilled), findsOneWidget);
      expect(find.byIcon(AppIcons.favoriteFilled), findsOneWidget);

      final metadataTopLeft = tester.getTopLeft(find.text('Idioms / US'));
      final flashcardTopLeft = tester.getTopLeft(
        find.byIcon(AppIcons.flashcardsFilled),
      );
      final favTopLeft = tester.getTopLeft(
        find.byIcon(AppIcons.favoriteFilled),
      );
      expect(flashcardTopLeft.dx, greaterThan(metadataTopLeft.dx));
      expect(favTopLeft.dx, greaterThan(flashcardTopLeft.dx));
    },
  );

  testWidgets(
    'ContentCard renders saying type and AU / compound region labels',
    (tester) async {
      const content = ContentEntity(
        id: 4,
        englishText: 'Fair dinkum',
        arabicText: 'حقيقي وصادق',
        type: ContentType.saying,
        region: ContentRegion.ukAu,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: const MaterialTheme().light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ContentCard(content: content, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Sayings / UK • AU'), findsOneWidget);
    },
  );
}
