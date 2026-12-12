import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/material_theme.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/database/app_database.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/core/utils/helpers/ui/app_navigator.dart';
import 'package:idiomer/features/content/data/datasources/content_local_datasource.dart';
import 'package:idiomer/features/flashcards/data/datasources/flashcards_local_datasource.dart';
import 'package:idiomer/features/flashcards/data/repositories/flashcards_repository_impl.dart';
import 'package:idiomer/features/flashcards/domain/usecases/get_group_study_cards_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/presentation/pages/flashcard_study_page.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_back_card.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_front_card.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../content/content_local_datasource_test.dart';

class _MockFlutterTts extends Mock implements FlutterTts {}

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
    'FlashcardStudyPage plays TTS on front and back faces, toggles stop, and stops on page change',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await seedTestDatabase(db);

      final contentDs = ContentLocalDataSourceImpl(database: db);
      final flashcardsDs = FlashcardsLocalDataSourceImpl(
        database: db,
        contentLocalDataSource: contentDs,
      );
      final repository = FlashcardsRepositoryImpl(
        localDataSource: flashcardsDs,
      );

      final group = await repository.createGroup(name: 'TTS Deck');
      await repository.addContentToGroup(groupId: group.id, contentId: 1);
      await repository.addContentToGroup(groupId: group.id, contentId: 2);

      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      await settingsCubit.changeFlashcardAutoplay(false);
      await settingsCubit.changeTtsAccent(TtsAccent.uk);
      await settingsCubit.changeTtsSpeechRate(0.6);

      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settingsCubit,
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FlashcardStudyPage(
              groupId: group.id,
              getStudyCards: GetGroupStudyCardsUseCase(repository),
              watchGroup: WatchFlashcardGroupUseCase(repository),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Front face shows one listen button and tapping it does not flip the card.
      expect(find.byType(FlashcardFrontCard), findsOneWidget);
      expect(find.byType(FlashcardBackCard), findsNothing);
      expect(find.byIcon(AppIcons.volume), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.volume));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardFrontCard), findsOneWidget);
      expect(find.byType(FlashcardBackCard), findsNothing);
      verify(() => mockFlutterTts.setLanguage('en-GB')).called(1);
      verify(() => mockFlutterTts.setSpeechRate(0.6)).called(1);
      verify(() => mockFlutterTts.speak('Break the ice')).called(1);

      // Active utterance toggles button to stop icon; tapping again stops TTS.
      expect(find.byIcon(AppIcons.stop), findsOneWidget);
      await tester.tap(find.byIcon(AppIcons.stop));
      await tester.pumpAndSettle();
      expect(find.byIcon(AppIcons.volume), findsOneWidget);

      // Tap card text to flip to the back face.
      await tester.tap(find.text('Break the ice'));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardBackCard), findsOneWidget);
      final backVolumeButtons = find.byIcon(AppIcons.volume);
      expect(backVolumeButtons, findsNWidgets(3));

      // Back face speaks idiom, meaning (markers stripped), and example.
      await tester.tap(backVolumeButtons.at(0));
      await tester.pumpAndSettle();
      verify(() => mockFlutterTts.speak('Break the ice')).called(1);

      await tester.tap(find.byIcon(AppIcons.volume).first);
      await tester.pumpAndSettle();
      verify(
        () => mockFlutterTts.speak(
          'To start a friendly conversation and relieve tension.',
        ),
      ).called(1);

      final exampleSpeakButton = find.byIcon(AppIcons.volume).last;
      await tester.ensureVisible(exampleSpeakButton);
      await tester.pumpAndSettle();
      await tester.tap(exampleSpeakButton);
      await tester.pumpAndSettle();
      verify(
        () => mockFlutterTts.speak('She told a joke to break the ice.'),
      ).called(1);
      expect(ttsService.activeUtteranceId.value, isNotNull);

      // Advancing to next card stops active TTS.
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(ttsService.activeUtteranceId.value, isNull);
      expect(find.text('Call it a day'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );

  testWidgets(
    'FlashcardStudyPage autoplays unflipped idiom on load and card changes when flashcardAutoplay is enabled',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      await seedTestDatabase(db);

      final contentDs = ContentLocalDataSourceImpl(database: db);
      final flashcardsDs = FlashcardsLocalDataSourceImpl(
        database: db,
        contentLocalDataSource: contentDs,
      );
      final repository = FlashcardsRepositoryImpl(
        localDataSource: flashcardsDs,
      );

      final group = await repository.createGroup(name: 'Autoplay Deck');
      await repository.addContentToGroup(groupId: group.id, contentId: 1);
      await repository.addContentToGroup(groupId: group.id, contentId: 2);

      final settingsCubit = sl<SettingsCubit>();
      addTearDown(settingsCubit.close);
      await settingsCubit.changeFlashcardAutoplay(true);

      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: settingsCubit,
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            theme: const MaterialTheme().light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FlashcardStudyPage(
              groupId: group.id,
              getStudyCards: GetGroupStudyCardsUseCase(repository),
              watchGroup: WatchFlashcardGroupUseCase(repository),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Autoplays first unflipped card on load.
      verify(() => mockFlutterTts.speak('Break the ice')).called(1);

      // Flipping to the back does not trigger another speak call.
      await tester.tap(find.text('Break the ice'));
      await tester.pumpAndSettle();
      verifyNever(() => mockFlutterTts.speak(any()));

      // Advancing to next card autoplays the new unflipped card.
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      verify(() => mockFlutterTts.speak('Call it a day')).called(1);

      // Swiping back autoplays the previous card's idiom.
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      verify(() => mockFlutterTts.speak('Break the ice')).called(1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 50));
      await db.close();
    },
  );
}
