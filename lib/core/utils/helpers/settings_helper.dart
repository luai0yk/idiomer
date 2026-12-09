import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/services/cash/cash_keys.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/features/settings/domain/entities/app_settings.dart';
import 'package:idiomer/features/settings/presentation/cubit/settings_cubit.dart';

class SettingsHelper {
  SettingsHelper._();

  static final CashService _cash = CashService.instance;

  static ThemeMode get currentTheme {
    final String? storedTheme = _cash.getString(CashKeys.themeMode);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == storedTheme,
      orElse: () => ThemeMode.system,
    );
  }

  static String getThemeName(BuildContext context, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return context.l10n.system;
      case ThemeMode.light:
        return context.l10n.light;
      case ThemeMode.dark:
        return context.l10n.dark;
    }
  }

  static Locale get currentLocale {
    final String? storedLang = _cash.getString(CashKeys.languageCode);

    return Locale(
      storedLang ?? PlatformDispatcher.instance.locale.languageCode,
    );
  }

  static String get currentLangCode => currentLocale.languageCode;

  static bool get isArabic => currentLangCode == 'ar';

  static bool get showTranslation =>
      _cash.getBool(CashKeys.showTranslation, defaultValue: true);

  static ContentTapAction get contentTapAction {
    final stored = _cash.getString(CashKeys.contentTapAction);
    return ContentTapAction.values.firstWhere(
      (action) => action.name == stored,
      orElse: () => ContentTapAction.details,
    );
  }

  static DefaultAppTab get defaultTab {
    final stored = _cash.getString(CashKeys.defaultTab);
    return DefaultAppTab.values.firstWhere(
      (tab) => tab.name == stored,
      orElse: () => DefaultAppTab.home,
    );
  }

  static TtsAccent get ttsAccent {
    final stored = _cash.getString(CashKeys.ttsAccent);
    return TtsAccent.values.firstWhere(
      (accent) => accent.name == stored,
      orElse: () => TtsAccent.us,
    );
  }

  static String? get ttsVoiceName => _cash.getString(CashKeys.ttsVoiceName);

  static String? get ttsVoiceLocale => _cash.getString(CashKeys.ttsVoiceLocale);

  static double get ttsSpeechRate =>
      (_cash.getDouble(CashKeys.ttsSpeechRate) ?? 0.5).clamp(0.25, 1.0);

  static bool get flashcardAutoplay =>
      _cash.getBool(CashKeys.flashcardAutoplay, defaultValue: false);

  static String getTtsAccentName(BuildContext context, TtsAccent accent) {
    final l10n = context.l10n;
    switch (accent) {
      case TtsAccent.us:
        return l10n.us;
      case TtsAccent.uk:
        return l10n.uk;
      case TtsAccent.au:
        return l10n.au;
    }
  }

  static String formatSpeechRate(double rate) {
    final multiplier = rate / 0.5;
    return '${multiplier.toStringAsFixed(1)}x';
  }

  static String getDefaultTabName(BuildContext context, DefaultAppTab tab) {
    final l10n = context.l10n;
    switch (tab) {
      case DefaultAppTab.home:
        return l10n.home;
      case DefaultAppTab.explore:
        return l10n.explore;
      case DefaultAppTab.flashcards:
        return l10n.flashcards;
    }
  }

  static String getContentTapActionName(
    BuildContext context,
    ContentTapAction action,
  ) {
    final l10n = context.l10n;
    switch (action) {
      case ContentTapAction.details:
        return l10n.details;
      case ContentTapAction.share:
        return l10n.shareSheet;
    }
  }

  static String routeForDefaultTab(DefaultAppTab tab) {
    switch (tab) {
      case DefaultAppTab.home:
        return AppRoutes.home;
      case DefaultAppTab.explore:
        return AppRoutes.explore;
      case DefaultAppTab.flashcards:
        return AppRoutes.flashcards;
    }
  }

  /// Subscribes to [SettingsCubit] when present, falling back to cached prefs
  /// for isolated widget tests that omit the root cubit.
  static bool watchShowTranslation(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return showTranslation;
    }
    return context.select((SettingsCubit cubit) => cubit.state.showTranslation);
  }

  static bool readShowTranslation(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return showTranslation;
    }
    return context.read<SettingsCubit>().state.showTranslation;
  }

  static ContentTapAction watchContentTapAction(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return contentTapAction;
    }
    return context.select(
      (SettingsCubit cubit) => cubit.state.contentTapAction,
    );
  }

  static ContentTapAction readContentTapAction(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return contentTapAction;
    }
    return context.read<SettingsCubit>().state.contentTapAction;
  }

  static DefaultAppTab readDefaultTab(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return defaultTab;
    }
    return context.read<SettingsCubit>().state.defaultTab;
  }

  static ({
    TtsAccent accent,
    String? voiceName,
    String? voiceLocale,
    double speechRate,
  })
  readTtsConfig(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return (
        accent: ttsAccent,
        voiceName: ttsVoiceName,
        voiceLocale: ttsVoiceLocale,
        speechRate: ttsSpeechRate,
      );
    }
    final state = context.read<SettingsCubit>().state;
    return (
      accent: state.ttsAccent,
      voiceName: state.ttsVoiceName,
      voiceLocale: state.ttsVoiceLocale,
      speechRate: state.ttsSpeechRate,
    );
  }

  static bool readFlashcardAutoplay(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<BlocProvider<SettingsCubit>>() ==
        null) {
      return flashcardAutoplay;
    }
    return context.read<SettingsCubit>().state.flashcardAutoplay;
  }
}
