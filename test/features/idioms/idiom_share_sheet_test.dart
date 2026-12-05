import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_detail_entity.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_share_sheet.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const idiom = IdiomDetailEntity(
    id: 1,
    englishText: 'Break the ice',
    arabicText: 'يكسر الجمود',
    categories: [
      CategoryEntity(
        id: 'social',
        displayOrder: 1,
        englishName: 'Social',
        arabicName: 'اجتماعي',
      ),
    ],
    definitions: [
      IdiomDefinitionEntity(
        id: 1,
        displayOrder: 1,
        englishMeaning: 'To make people feel **more relaxed**.',
        arabicMeaning: 'جعل الناس يشعرون **بالراحة**.',
      ),
    ],
    examples: [
      IdiomExampleEntity(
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
    'IdiomShareSheet copy, share text, other, and WhatsApp work with SettingsCubit in tree',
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
      final whatsappTexts = <String>[];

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
              body: IdiomShareSheet(
                idiom: idiom,
                onShareText: (text) async => sharedTexts.add(text),
                onShareWhatsApp: (text) async {
                  whatsappTexts.add(text);
                  return true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(copiedText, isNotNull);
      expect(copiedText, contains('Break the ice'));
      expect(copiedText, contains('يكسر الجمود'));
      expect(find.text('Copied to clipboard'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Wait for the copy toast to dismiss so it doesn't cover row-2 buttons.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Share Text'));
      await tester.pump();
      expect(sharedTexts, hasLength(1));
      expect(sharedTexts.first, contains('Break the ice'));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Other'));
      await tester.pump();
      expect(sharedTexts, hasLength(2));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('WhatsApp'));
      await tester.pump();
      expect(whatsappTexts, hasLength(1));
      expect(whatsappTexts.first, contains('Break the ice'));
      expect(tester.takeException(), isNull);
    },
  );
}
