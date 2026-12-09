import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_cubit.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_state.dart';
import 'package:idiomer/features/content/presentation/pages/content_detail_page.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFlutterTts extends Mock implements FlutterTts {}

class _FakeContentDetailCubit extends Cubit<ContentDetailState>
    implements ContentDetailCubit {
  _FakeContentDetailCubit(super.initialState);

  @override
  Future<void> watchContent(int contentId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _MockFlutterTts mockFlutterTts;
  late TtsService ttsService;

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    mockFlutterTts = _MockFlutterTts();
    when(() => mockFlutterTts.stop()).thenAnswer((_) async => 1);
    when(() => mockFlutterTts.setLanguage(any())).thenAnswer((_) async => 1);
    when(() => mockFlutterTts.setVoice(any())).thenAnswer((_) async => 1);
    when(() => mockFlutterTts.clearVoice()).thenAnswer((_) async => 1);
    when(() => mockFlutterTts.setSpeechRate(any())).thenAnswer((_) async => 1);
    when(() => mockFlutterTts.speak(any())).thenAnswer((_) async => 1);

    ttsService = TtsService(flutterTts: mockFlutterTts);
    sl.registerSingleton<TtsService>(ttsService, dispose: (t) => t.dispose());
    await initDependencies();
  });

  testWidgets(
    'IdiomDetailPage plays TTS for idiom, definition, and example with stripped markers',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      await settingsCubit.changeTtsAccent(TtsAccent.uk);
      await settingsCubit.changeTtsSpeechRate(0.6);

      const detail = ContentDetailEntity(
        id: 7,
        englishText: 'Break the ice',
        arabicText: 'يكسر الجمود',
        definitions: [
          ContentDefinitionEntity(
            id: 11,
            displayOrder: 1,
            englishMeaning: 'To **make people feel** relaxed.',
            arabicMeaning: 'جعل الناس يشعرون بالراحة.',
          ),
        ],
        examples: [
          ContentExampleEntity(
            id: 21,
            displayOrder: 1,
            englishSentence: 'He told a joke to **break the ice**.',
            arabicSentence: 'روى نكتة لكسر الجمود.',
          ),
        ],
        categories: [],
        isFavorite: false,
      );

      final detailCubit = _FakeContentDetailCubit(
        const ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: detail,
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<ContentDetailCubit>.value(value: detailCubit),
          ],
          child: MaterialApp(
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ContentDetailPage(contentId: 7),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final listenButtons = find.byIcon(AppIcons.volume);
      expect(listenButtons, findsNWidgets(3));

      await tester.tap(listenButtons.at(0));
      await tester.pumpAndSettle();
      verify(() => mockFlutterTts.setLanguage('en-GB')).called(1);
      verify(() => mockFlutterTts.setSpeechRate(0.6)).called(1);
      verify(() => mockFlutterTts.speak('Break the ice')).called(1);

      await tester.tap(find.byIcon(AppIcons.volume).first);
      await tester.pumpAndSettle();
      verify(
        () => mockFlutterTts.speak('To make people feel relaxed.'),
      ).called(1);

      await tester.tap(find.byIcon(AppIcons.volume).last);
      await tester.pumpAndSettle();
      verify(
        () => mockFlutterTts.speak('He told a joke to break the ice.'),
      ).called(1);
    },
  );

  testWidgets(
    'IdiomDetailPage renders Arabic definition, example, and notes smaller than English with unified style',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);

      const detail = ContentDetailEntity(
        id: 8,
        englishText: 'Break the ice',
        arabicText: 'يكسر الجمود',
        definitions: [
          ContentDefinitionEntity(
            id: 12,
            displayOrder: 1,
            englishMeaning: 'To make people feel relaxed.',
            arabicMeaning: 'جعل الناس يشعرون بالراحة.',
          ),
        ],
        examples: [
          ContentExampleEntity(
            id: 22,
            displayOrder: 1,
            englishSentence: 'He told a joke to break the ice.',
            arabicSentence: 'روى نكتة لكسر الجمود.',
          ),
        ],
        englishNotes: 'Often used at social gatherings.',
        arabicNotes: 'يُستخدم غالباً في التجمعات الاجتماعية.',
        categories: [],
        isFavorite: false,
      );

      final detailCubit = _FakeContentDetailCubit(
        const ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: detail,
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<ContentDetailCubit>.value(value: detailCubit),
          ],
          child: MaterialApp(
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ContentDetailPage(contentId: 8),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final enDef = tester.widget<Text>(
        find.text('To make people feel relaxed.'),
      );
      final arDef = tester.widget<Text>(find.text('جعل الناس يشعرون بالراحة.'));
      final enEx = tester.widget<Text>(
        find.text('He told a joke to break the ice.'),
      );
      final arEx = tester.widget<Text>(find.text('روى نكتة لكسر الجمود.'));

      await tester.scrollUntilVisible(
        find.text('يُستخدم غالباً في التجمعات الاجتماعية.'),
        200,
      );
      await tester.pumpAndSettle();

      final enNote = tester.widget<Text>(
        find.text('Often used at social gatherings.'),
      );
      final arNote = tester.widget<Text>(
        find.text('يُستخدم غالباً في التجمعات الاجتماعية.'),
      );

      expect(arDef.style!.fontSize, lessThan(enDef.style!.fontSize!));
      expect(arEx.style!.fontSize, lessThan(enEx.style!.fontSize!));
      expect(arNote.style!.fontSize, lessThan(enNote.style!.fontSize!));

      expect(arDef.style!.fontSize, arEx.style!.fontSize);
      expect(arEx.style!.fontSize, arNote.style!.fontSize);
      expect(arDef.style!.height, 1.4);
      expect(arEx.style!.height, 1.4);
      expect(arNote.style!.height, 1.4);
      expect(arDef.style!.color, arEx.style!.color);
      expect(arEx.style!.color, arNote.style!.color);
    },
  );

  testWidgets(
    'IdiomDetailPage renders variants section with region tags and speaks variant on tap',
    (tester) async {
      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);

      const detail = ContentDetailEntity(
        id: 9,
        englishText: 'Knock on wood',
        arabicText: 'يدق الخشب',
        type: ContentType.expression,
        region: ContentRegion.us,
        variants: [
          ContentVariantEntity(
            id: 101,
            variantText: 'Touch wood',
            region: ContentRegion.uk,
          ),
          ContentVariantEntity(
            id: 102,
            variantText: 'Knock wood',
            region: ContentRegion.both,
          ),
        ],
        definitions: [],
        examples: [],
        categories: [],
        isFavorite: false,
      );

      final detailCubit = _FakeContentDetailCubit(
        const ContentDetailState(
          status: ContentDetailStatus.loaded,
          content: detail,
        ),
      );
      addTearDown(detailCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settingsCubit),
            BlocProvider<ContentDetailCubit>.value(value: detailCubit),
          ],
          child: MaterialApp(
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const ContentDetailPage(contentId: 9),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Expression / US'), findsOneWidget);
      expect(find.text('Also phrased as'), findsOneWidget);
      expect(
        find.ancestor(
          of: find.text('Touch wood'),
          matching: find.byWidgetPredicate(
            (w) =>
                w is SingleChildScrollView &&
                w.scrollDirection == Axis.horizontal,
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('Touch wood'), findsOneWidget);
      expect(find.text('UK'), findsOneWidget);
      expect(find.text('Knock wood'), findsOneWidget);

      await tester.tap(find.text('Touch wood'));
      await tester.pump();
      verify(() => mockFlutterTts.speak('Touch wood')).called(1);
    },
  );
}
