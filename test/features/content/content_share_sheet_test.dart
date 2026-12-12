import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:idiomer/shared/widgets/content/content_share_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await initDependencies();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets(
    'ContentShareSheet copy and share text work with SettingsCubit in tree',
    (tester) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });

      final sharedTexts = <String>[];

      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);

      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settingsCubit,
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ContentShareSheet(
                content: content,
                onShareText: (text) async => sharedTexts.add(text),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Save Image'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Share Image'), findsOneWidget);
      expect(find.text('Share Text'), findsOneWidget);
      expect(find.text('Hide content translation'), findsOneWidget);
      expect(find.text('Hide meaning & example translation'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Hide content translation')).dy,
        greaterThan(tester.getBottomLeft(find.text('Copy')).dy),
      );
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Other'), findsNothing);

      // By default, content translation is shown and meaning/example translations are hidden.
      expect(find.text('يكسر الجمود'), findsOneWidget);
      expect(
        find.text('جعل الناس يشعرون بالراحة.', findRichText: true),
        findsNothing,
      );
      expect(
        find.text('روى نكتة لكسر الجمود.', findRichText: true),
        findsNothing,
      );

      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(copiedText, isNotNull);
      expect(copiedText, contains('Break the ice'));
      expect(copiedText, contains('يكسر الجمود'));
      expect(copiedText, isNot(contains('جعل الناس يشعرون بالراحة.')));
      expect(copiedText, isNot(contains('روى نكتة لكسر الجمود.')));
      expect(find.text('Copied to clipboard'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Wait for the copy toast to dismiss so it doesn't cover buttons.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Uncheck "Hide meaning & example translation": card & shared text show both.
      await tester.tap(find.text('Hide meaning & example translation'));
      await tester.pumpAndSettle();
      expect(find.text('يكسر الجمود'), findsOneWidget);
      expect(
        find.text('جعل الناس يشعرون بالراحة.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('روى نكتة لكسر الجمود.', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.text('Share Text'));
      await tester.pump();
      expect(sharedTexts, hasLength(1));
      expect(sharedTexts.last, contains('Break the ice'));
      expect(sharedTexts.last, contains('يكسر الجمود'));
      expect(sharedTexts.last, contains('جعل الناس يشعرون بالراحة.'));
      expect(sharedTexts.last, contains('روى نكتة لكسر الجمود.'));
      expect(tester.takeException(), isNull);

      // Hide content translation only: card & shared text omit content Arabic.
      await tester.tap(find.text('Hide content translation'));
      await tester.pumpAndSettle();
      expect(find.text('يكسر الجمود'), findsNothing);
      expect(
        find.text('جعل الناس يشعرون بالراحة.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('روى نكتة لكسر الجمود.', findRichText: true),
        findsOneWidget,
      );

      await tester.tap(find.text('Share Text'));
      await tester.pump();
      expect(sharedTexts, hasLength(2));
      expect(sharedTexts.last, contains('Break the ice'));
      expect(sharedTexts.last, isNot(contains('يكسر الجمود')));
      expect(sharedTexts.last, contains('جعل الناس يشعرون بالراحة.'));
      expect(sharedTexts.last, contains('روى نكتة لكسر الجمود.'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ContentShareSheet initializes hide options from showTranslation=false and allows re-enabling locally',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      await settingsCubit.changeShowTranslation(false);

      final sharedTexts = <String>[];

      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settingsCubit,
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ContentShareSheet(
                content: content,
                onShareText: (text) async => sharedTexts.add(text),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('يكسر الجمود'), findsNothing);
      expect(
        find.text('جعل الناس يشعرون بالراحة.', findRichText: true),
        findsNothing,
      );

      // Uncheck "Hide content translation" to reveal content translation locally.
      await tester.tap(find.text('Hide content translation'));
      await tester.pumpAndSettle();
      expect(find.text('يكسر الجمود'), findsOneWidget);
      expect(
        find.text('جعل الناس يشعرون بالراحة.', findRichText: true),
        findsNothing,
      );

      await tester.tap(find.text('Share Text'));
      await tester.pump();
      expect(sharedTexts.single, contains('يكسر الجمود'));
      expect(sharedTexts.single, isNot(contains('جعل الناس يشعرون بالراحة.')));
      expect(settingsCubit.state.showTranslation, isFalse);
    },
  );
}
