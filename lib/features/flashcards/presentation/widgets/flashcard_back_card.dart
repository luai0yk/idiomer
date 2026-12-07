import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_detail_entity.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// Back face of a study flashcard styled after the Idiom of the Day card.
class FlashcardBackCard extends StatelessWidget {
  final IdiomDetailEntity card;
  final String? activeUtteranceId;
  final void Function(String text, String utteranceId)? onSpeak;
  final void Function(String text)? onCopy;

  const FlashcardBackCard({
    super.key,
    required this.card,
    this.activeUtteranceId,
    this.onSpeak,
    this.onCopy,
  });

  static String idiomUtteranceId(int cardId) => 'flashcard_idiom_$cardId';

  static String meaningUtteranceId(int cardId, int definitionId) =>
      'flashcard_def_${cardId}_$definitionId';

  static String exampleUtteranceId(int cardId, int exampleId) =>
      'flashcard_ex_${cardId}_$exampleId';

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final showTranslation = SettingsHelper.watchShowTranslation(context);

    final primary = colorScheme.primary;
    final tertiary = colorScheme.tertiary;
    final onPrimary = colorScheme.onPrimary;
    final meaning = card.definitions.firstOrNull;
    final example = card.examples.firstOrNull;
    final categoryName = card.categories.firstOrNull?.localizedName(
      isArabic: isArabic,
    );
    final currentIdiomUtteranceId = idiomUtteranceId(card.id);
    final isSpeakingIdiom = activeUtteranceId == currentIdiomUtteranceId;

    final cardGradient = LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      stops: const [0.0, 0.65, 1.0],
      colors: [
        primary,
        Color.lerp(primary, tertiary, 0.14) ?? primary,
        Color.lerp(primary, tertiary, 0.28) ?? primary,
      ],
    );

    return MyCard.elevated(
      width: double.infinity,
      height: double.infinity,
      gradient: cardGradient,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      customShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.24),
          blurRadius: context.setSize(22),
          offset: Offset(0, context.setSize(10)),
        ),
      ],
      child: Stack(
        fit: StackFit.expand,
        children: [
          PositionedDirectional(
            top: -context.setSize(38),
            end: -context.setSize(30),
            child: Container(
              width: context.setSize(148),
              height: context.setSize(148),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    onPrimary.withValues(alpha: 0.14),
                    onPrimary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: context.setSize(26),
            left: -context.setSize(12),
            child: Transform.rotate(
              angle: -0.1,
              child: MyIcon(
                icon: AppIcons.quoteUp,
                size: context.setSize(84),
                color: onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -context.setSize(14),
            right: context.setSize(6),
            child: Transform.rotate(
              angle: -0.08,
              child: MyIcon(
                icon: AppIcons.quoteDown,
                size: context.setSize(88),
                color: onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    context.spaceL,
                    context.spaceL,
                    context.spaceL,
                    0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      MyIconButton.solid(
                        icon: AppIcons.copy,
                        backgroundColor: onPrimary.withValues(alpha: 0.14),
                        iconColor: onPrimary,
                        tooltip: l10n.copy,
                        onPressed: () => _copyText(
                          showTranslation && card.arabicText.trim().isNotEmpty
                              ? '${card.englishText}\n${card.arabicText}'
                              : card.englishText,
                          l10n.copiedToClipboard,
                        ),
                      ),
                      if (onSpeak != null) ...[
                        context.horizontalSpace(8),
                        MyIconButton.solid(
                          icon: isSpeakingIdiom
                              ? AppIcons.stop
                              : AppIcons.volume,
                          backgroundColor: onPrimary.withValues(
                            alpha: isSpeakingIdiom ? 0.24 : 0.14,
                          ),
                          iconColor: onPrimary,
                          tooltip: isSpeakingIdiom
                              ? l10n.stopSpeaking
                              : l10n.listen,
                          autoLoading: false,
                          onPressed: () => onSpeak!(
                            card.englishText,
                            currentIdiomUtteranceId,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        context.spaceXl,
                        context.spaceS,
                        context.spaceXl,
                        categoryName != null ? context.spaceM : context.spaceXl,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            card.englishText,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.ltr,
                            style: textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: onPrimary,
                              height: 1.25,
                            ),
                          ),
                          if (showTranslation &&
                              card.arabicText.trim().isNotEmpty) ...[
                            context.verticalSpace(6),
                            Text(
                              card.arabicText,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: onPrimary.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                          if (meaning != null) ...[
                            context.verticalSpace(18),
                            _buildFrostedPanel(
                              context: context,
                              watermarkLabel: l10n.meaningLabel,
                              englishText: meaning.englishMeaning,
                              arabicText: showTranslation
                                  ? meaning.arabicMeaning
                                  : null,
                              copyValue:
                                  showTranslation &&
                                      meaning.arabicMeaning.trim().isNotEmpty
                                  ? '${meaning.englishMeaning}\n${meaning.arabicMeaning}'
                                  : meaning.englishMeaning,
                              italicEnglish: false,
                              fillAlpha: 0.13,
                              textTheme: textTheme,
                              onPrimary: onPrimary,
                              l10n: l10n,
                              isSpeaking:
                                  activeUtteranceId ==
                                  meaningUtteranceId(card.id, meaning.id),
                              onSpeak: onSpeak == null
                                  ? null
                                  : () => onSpeak!(
                                      meaning.englishMeaning,
                                      meaningUtteranceId(card.id, meaning.id),
                                    ),
                            ),
                          ],
                          if (example != null) ...[
                            context.verticalSpace(12),
                            _buildFrostedPanel(
                              context: context,
                              watermarkLabel: l10n.exampleLabel,
                              englishText: '"${example.englishSentence}"',
                              arabicText: showTranslation
                                  ? example.arabicSentence
                                  : null,
                              copyValue:
                                  showTranslation &&
                                      example.arabicSentence.trim().isNotEmpty
                                  ? '${example.englishSentence}\n${example.arabicSentence}'
                                  : example.englishSentence,
                              italicEnglish: true,
                              fillAlpha: 0.10,
                              textTheme: textTheme,
                              onPrimary: onPrimary,
                              l10n: l10n,
                              isSpeaking:
                                  activeUtteranceId ==
                                  exampleUtteranceId(card.id, example.id),
                              onSpeak: onSpeak == null
                                  ? null
                                  : () => onSpeak!(
                                      example.englishSentence,
                                      exampleUtteranceId(card.id, example.id),
                                    ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                if (categoryName != null)
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      context.spaceL,
                      0,
                      context.spaceL,
                      context.spaceL,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _buildCategoryPill(
                        context,
                        categoryName,
                        textTheme,
                        onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPill(
    BuildContext context,
    String categoryName,
    TextTheme textTheme,
    Color onPrimary,
  ) {
    return MyCard.filled(
      color: onPrimary.withValues(alpha: 0.14),
      borderRadius: context.brCircular,
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceS,
        vertical: context.spaceXs,
      ),
      child: Text(
        categoryName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: onPrimary.withValues(alpha: 0.95),
        ),
      ),
    );
  }

  Widget _buildFrostedPanel({
    required BuildContext context,
    required String watermarkLabel,
    required String englishText,
    required String? arabicText,
    required String copyValue,
    required bool italicEnglish,
    required double fillAlpha,
    required TextTheme textTheme,
    required Color onPrimary,
    required AppLocalizations l10n,
    required bool isSpeaking,
    required VoidCallback? onSpeak,
  }) {
    final fontStyle = italicEnglish ? FontStyle.italic : FontStyle.normal;
    final highlightColor = onPrimary.withValues(alpha: 0.7);
    final hasArabic = arabicText != null && arabicText.trim().isNotEmpty;

    return MyCard.bordered(
      color: onPrimary.withValues(alpha: fillAlpha),
      borderColor: onPrimary.withValues(alpha: 0.2),
      borderRadius: context.brL,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            bottom: -context.setSize(6),
            left: context.setSize(10),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: SelectionContainer.disabled(
                  child: Text(
                    watermarkLabel,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: context.setSize(42),
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: onPrimary.withValues(alpha: 0.06),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: context.insetsAllM,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Keep TTS/copy controls pinned to the LTR start next to English text in all locales.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          if (onSpeak != null)
                            MyIconButton.ghost(
                              icon: isSpeaking
                                  ? AppIcons.stop
                                  : AppIcons.volume,
                              iconSize: context.iconS,
                              buttonSize: context.setSize(24),
                              iconColor: onPrimary,
                              tooltip: isSpeaking
                                  ? l10n.stopSpeaking
                                  : l10n.listen,
                              autoLoading: false,
                              onPressed: onSpeak,
                            ),
                          MyIconButton.ghost(
                            icon: AppIcons.copy,
                            iconSize: context.iconS,
                            buttonSize: context.setSize(24),
                            iconColor: onPrimary,
                            tooltip: l10n.copy,
                            onPressed: () => _copyText(
                              HighlightedMarkupText.stripMarkers(copyValue),
                              l10n.copiedToClipboard,
                            ),
                          ),
                        ],
                      ),
                      context.horizontalSpace(5),
                      Expanded(
                        child: HighlightedMarkupText(
                          englishText,
                          textDirection: TextDirection.ltr,
                          style: textTheme.bodyMedium?.copyWith(
                            fontStyle: fontStyle,
                            color: onPrimary.withValues(alpha: 0.94),
                            height: 1.4,
                          ),
                          highlightStyle: textTheme.bodyMedium?.copyWith(
                            fontStyle: fontStyle,
                            color: onPrimary,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                            decorationColor: highlightColor,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasArabic) ...[
                  context.verticalSpace(6),
                  HighlightedMarkupText(
                    arabicText,
                    textDirection: TextDirection.rtl,
                    style: textTheme.bodySmall?.copyWith(
                      color: onPrimary.withValues(alpha: 0.86),
                      height: 1.4,
                    ),
                    highlightStyle: textTheme.bodySmall?.copyWith(
                      color: onPrimary,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                      decorationColor: highlightColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyText(String text, String toastMessage) async {
    if (onCopy != null) {
      onCopy!(text);
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    ToastHelper.show(msg: toastMessage, status: ToastStatus.success);
  }
}
