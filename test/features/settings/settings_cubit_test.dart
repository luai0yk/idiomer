import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_locales.dart';
import 'package:idiomer/core/services/cash/cash_keys.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/features/settings/domain/entities/app_settings.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_state.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockFlutterTts extends Mock implements FlutterTts {}

void main() {
  group('SettingsCubit', () {
    setUp(() async {
      await sl.reset();
    });

    test('loads defaults when storage is empty', () async {
      SharedPreferences.setMockInitialValues({});
      await initDependencies();

      final cubit = sl<SettingsCubit>();
      expect(
        cubit.state,
        const SettingsState(
          themeMode: ThemeMode.system,
          langCode: LangCode.system,
          showTranslation: true,
          contentTapAction: ContentTapAction.details,
          defaultTab: DefaultAppTab.home,
          ttsAccent: TtsAccent.us,
          ttsVoiceName: null,
          ttsVoiceLocale: null,
          ttsSpeechRate: 0.5,
          flashcardAutoplay: true,
        ),
      );
      expect(cubit.state.locale, isNull);
      await cubit.close();
    });

    test('loads persisted settings values', () async {
      SharedPreferences.setMockInitialValues({
        CashKeys.themeMode: ThemeMode.dark.name,
        CashKeys.languageCode: LangCode.ar.name,
        CashKeys.showTranslation: false,
        CashKeys.contentTapAction: ContentTapAction.share.name,
        CashKeys.defaultTab: DefaultAppTab.flashcards.name,
        CashKeys.ttsAccent: TtsAccent.uk.name,
        CashKeys.ttsVoiceName: 'en-gb-x-rjs-local',
        CashKeys.ttsVoiceLocale: 'en-GB',
        CashKeys.ttsSpeechRate: 0.65,
        CashKeys.flashcardAutoplay: false,
      });
      await initDependencies();

      final cubit = sl<SettingsCubit>();
      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.langCode, LangCode.ar);
      expect(cubit.state.locale, const Locale('ar'));
      expect(cubit.state.showTranslation, isFalse);
      expect(cubit.state.contentTapAction, ContentTapAction.share);
      expect(cubit.state.defaultTab, DefaultAppTab.flashcards);
      expect(cubit.state.ttsAccent, TtsAccent.uk);
      expect(cubit.state.ttsVoiceName, 'en-gb-x-rjs-local');
      expect(cubit.state.ttsVoiceLocale, 'en-GB');
      expect(cubit.state.ttsSpeechRate, 0.65);
      expect(cubit.state.flashcardAutoplay, isFalse);
      await cubit.close();
    });

    test(
      'persists theme, locale, translation, tap action, default tab, autoplay, and TTS updates',
      () async {
        SharedPreferences.setMockInitialValues({});
        await initDependencies();

        final cubit = sl<SettingsCubit>();
        final cash = sl<CashService>();

        await cubit.changeTheme(ThemeMode.light);
        expect(cubit.state.themeMode, ThemeMode.light);
        expect(cash.getString(CashKeys.themeMode), ThemeMode.light.name);

        await cubit.changeLocale(LangCode.en);
        expect(cubit.state.langCode, LangCode.en);
        expect(cubit.state.locale, const Locale('en'));
        expect(cash.getString(CashKeys.languageCode), LangCode.en.name);

        await cubit.changeLocale(LangCode.system);
        expect(cubit.state.langCode, LangCode.system);
        expect(cubit.state.locale, isNull);
        expect(cash.contains(CashKeys.languageCode), isFalse);

        await cubit.changeShowTranslation(false);
        expect(cubit.state.showTranslation, isFalse);
        expect(cash.getBool(CashKeys.showTranslation), isFalse);

        await cubit.changeContentTapAction(ContentTapAction.share);
        expect(cubit.state.contentTapAction, ContentTapAction.share);
        expect(
          cash.getString(CashKeys.contentTapAction),
          ContentTapAction.share.name,
        );

        await cubit.changeDefaultTab(DefaultAppTab.explore);
        expect(cubit.state.defaultTab, DefaultAppTab.explore);
        expect(cash.getString(CashKeys.defaultTab), DefaultAppTab.explore.name);

        await cubit.changeTtsVoice(
          const TtsVoiceOption(name: 'en-us-x-sfg-local', locale: 'en-US'),
        );
        expect(cubit.state.ttsVoiceName, 'en-us-x-sfg-local');
        expect(cubit.state.ttsVoiceLocale, 'en-US');

        // Switching accent clears previously chosen voice when no matching voices exist.
        await cubit.changeTtsAccent(TtsAccent.au);
        expect(cubit.state.ttsAccent, TtsAccent.au);
        expect(cash.getString(CashKeys.ttsAccent), TtsAccent.au.name);
        expect(cubit.state.ttsVoiceName, isNull);
        expect(cubit.state.ttsVoiceLocale, isNull);
        expect(cash.contains(CashKeys.ttsVoiceName), isFalse);

        await cubit.changeTtsSpeechRate(1.0);
        expect(cubit.state.ttsSpeechRate, 1.0);
        expect(cash.getDouble(CashKeys.ttsSpeechRate), 1.0);

        await cubit.changeFlashcardAutoplay(false);
        expect(cubit.state.flashcardAutoplay, isFalse);
        expect(cash.getBool(CashKeys.flashcardAutoplay), isFalse);

        await cubit.close();
      },
    );

    test(
      'changeTtsAccent selects matching speaker for the chosen accent when available',
      () async {
        SharedPreferences.setMockInitialValues({});
        final mockFlutterTts = _MockFlutterTts();
        when(() => mockFlutterTts.stop()).thenAnswer((_) async => 1);
        when(() => mockFlutterTts.getVoices).thenAnswer(
          (_) async => [
            {'name': 'en-us-x-sfg-local', 'locale': 'en-US'},
            {'name': 'en-gb-x-rjs-network', 'locale': 'en-GB'},
            {'name': 'en-gb-x-gba-local', 'locale': 'en-GB'},
          ],
        );

        final ttsService = TtsService(flutterTts: mockFlutterTts);
        sl.registerSingleton<TtsService>(
          ttsService,
          dispose: (t) => t.dispose(),
        );
        await initDependencies();

        final cubit = sl<SettingsCubit>();
        final cash = sl<CashService>();

        // Switching to UK selects the offline UK voice over the network one.
        await cubit.changeTtsAccent(TtsAccent.uk);
        expect(cubit.state.ttsAccent, TtsAccent.uk);
        expect(cubit.state.ttsVoiceName, 'en-gb-x-gba-local');
        expect(cubit.state.ttsVoiceLocale, 'en-GB');
        expect(cash.getString(CashKeys.ttsVoiceName), 'en-gb-x-gba-local');
        expect(cash.getString(CashKeys.ttsVoiceLocale), 'en-GB');

        // Switching to AU (no AU voice installed) clears speaker back to default.
        await cubit.changeTtsAccent(TtsAccent.au);
        expect(cubit.state.ttsAccent, TtsAccent.au);
        expect(cubit.state.ttsVoiceName, isNull);
        expect(cubit.state.ttsVoiceLocale, isNull);

        await cubit.close();
      },
    );
  });
}
