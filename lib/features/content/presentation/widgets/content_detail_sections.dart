import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// Section header with a leading icon used in [ContentDetailPage].
class ContentDetailSectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const ContentDetailSectionTitle({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return Row(
      children: [
        MyIcon(icon: icon, size: context.iconM, color: colorScheme.primary),
        context.horizontalSpace(8),
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// Card displaying a single definition meaning with TTS, copy, and translation.
class ContentDetailDefinitionCard extends StatelessWidget {
  final ContentDefinitionEntity definition;
  final bool showIndex;
  final int index;
  final bool showTranslation;
  final String? activeUtteranceId;
  final void Function(String text, String utteranceId)? onSpeak;
  final ValueChanged<String> onCopy;

  const ContentDetailDefinitionCard({
    super.key,
    required this.definition,
    required this.showIndex,
    required this.index,
    required this.showTranslation,
    required this.activeUtteranceId,
    required this.onSpeak,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final hasArabicMeaning =
        showTranslation && definition.arabicMeaning.trim().isNotEmpty;
    final utteranceId = 'def_${definition.id}';
    final copyValue = hasArabicMeaning
        ? '${definition.englishMeaning}\n${definition.arabicMeaning}'
        : definition.englishMeaning;

    return ContentDetailBilingualCard(
      displayText: showIndex
          ? '$index. ${definition.englishMeaning}'
          : definition.englishMeaning,
      speakText: definition.englishMeaning,
      utteranceId: utteranceId,
      isSpeaking: activeUtteranceId == utteranceId,
      arabicText: hasArabicMeaning ? definition.arabicMeaning : null,
      onSpeak: onSpeak == null
          ? null
          : () => onSpeak!(definition.englishMeaning, utteranceId),
      onCopy: () => onCopy(HighlightedMarkupText.stripMarkers(copyValue)),
    );
  }
}

/// Card displaying a single usage example with TTS, copy, and translation.
class ContentDetailExampleCard extends StatelessWidget {
  final ContentExampleEntity example;
  final bool showIndex;
  final int index;
  final bool showTranslation;
  final String? activeUtteranceId;
  final void Function(String text, String utteranceId)? onSpeak;
  final ValueChanged<String> onCopy;

  const ContentDetailExampleCard({
    super.key,
    required this.example,
    required this.showIndex,
    required this.index,
    required this.showTranslation,
    required this.activeUtteranceId,
    required this.onSpeak,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final hasArabicSentence =
        showTranslation && example.arabicSentence.trim().isNotEmpty;
    final utteranceId = 'ex_${example.id}';
    final copyValue = hasArabicSentence
        ? '${example.englishSentence}\n${example.arabicSentence}'
        : example.englishSentence;

    return ContentDetailBilingualCard(
      displayText: showIndex
          ? '$index. ${example.englishSentence}'
          : example.englishSentence,
      speakText: example.englishSentence,
      utteranceId: utteranceId,
      isSpeaking: activeUtteranceId == utteranceId,
      arabicText: hasArabicSentence ? example.arabicSentence : null,
      onSpeak: onSpeak == null
          ? null
          : () => onSpeak!(example.englishSentence, utteranceId),
      onCopy: () => onCopy(HighlightedMarkupText.stripMarkers(copyValue)),
    );
  }
}

/// Shared bilingual card used for definitions and examples on [ContentDetailPage].
class ContentDetailBilingualCard extends StatelessWidget {
  final String displayText;
  final String speakText;
  final String utteranceId;
  final bool isSpeaking;
  final String? arabicText;
  final VoidCallback? onSpeak;
  final VoidCallback onCopy;

  const ContentDetailBilingualCard({
    super.key,
    required this.displayText,
    required this.speakText,
    required this.utteranceId,
    required this.isSpeaking,
    required this.arabicText,
    required this.onSpeak,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _EnglishActionRow(
            displayText: displayText,
            isSpeaking: isSpeaking,
            onSpeak: onSpeak,
            onCopy: onCopy,
            l10n: l10n,
            textTheme: textTheme,
            colorScheme: colorScheme,
          ),
          if (arabicText != null) ...[
            context.verticalSpace(8),
            ContentDetailArabicText(text: arabicText!),
          ],
        ],
      ),
    );
  }
}

class _EnglishActionRow extends StatelessWidget {
  final String displayText;
  final bool isSpeaking;
  final VoidCallback? onSpeak;
  final VoidCallback onCopy;
  final AppLocalizations l10n;
  final TextTheme textTheme;
  final ColorScheme colorScheme;

  const _EnglishActionRow({
    required this.displayText,
    required this.isSpeaking,
    required this.onSpeak,
    required this.onCopy,
    required this.l10n,
    required this.textTheme,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    // Keep TTS/copy controls pinned to the LTR start next to English text in all locales.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              if (onSpeak != null)
                MyIconButton.ghost(
                  icon: isSpeaking ? AppIcons.stop : AppIcons.volume,
                  iconSize: context.iconS,
                  buttonSize: context.setSize(24),
                  iconColor: isSpeaking
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  tooltip: isSpeaking ? l10n.stop : l10n.listen,
                  autoLoading: false,
                  onPressed: onSpeak,
                ),
              MyIconButton.ghost(
                icon: AppIcons.copy,
                iconSize: context.iconS,
                buttonSize: context.setSize(24),
                tooltip: l10n.copy,
                autoLoading: false,
                onPressed: onCopy,
              ),
            ],
          ),
          context.horizontalSpace(5),
          Expanded(
            child: HighlightedMarkupText(
              displayText,
              textDirection: TextDirection.ltr,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card displaying optional English and Arabic usage notes.
class ContentDetailNotesCard extends StatelessWidget {
  final ContentDetailEntity content;
  final bool showTranslation;

  const ContentDetailNotesCard({
    super.key,
    required this.content,
    required this.showTranslation,
  });

  static bool hasNotes(
    ContentDetailEntity content, {
    required bool showTranslation,
  }) {
    return (content.englishNotes != null &&
            content.englishNotes!.trim().isNotEmpty) ||
        (showTranslation &&
            content.arabicNotes != null &&
            content.arabicNotes!.trim().isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final hasEn =
        content.englishNotes != null && content.englishNotes!.trim().isNotEmpty;
    final hasAr =
        showTranslation &&
        content.arabicNotes != null &&
        content.arabicNotes!.trim().isNotEmpty;

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasEn)
            Text(
              content.englishNotes!,
              textDirection: TextDirection.ltr,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          if (hasEn && hasAr) context.verticalSpace(8),
          if (hasAr) ContentDetailArabicText(text: content.arabicNotes!),
        ],
      ),
    );
  }
}

class ContentDetailArabicText extends StatelessWidget {
  final String text;

  const ContentDetailArabicText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return HighlightedMarkupText(
      text,
      textDirection: TextDirection.rtl,
      style: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
        height: 1.4,
      ),
    );
  }
}
