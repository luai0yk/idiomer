import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_back_panel.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

/// Back face of a study flashcard styled after the Daily Pick card.
class FlashcardBackCard extends StatelessWidget {
  final ContentDetailEntity card;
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

  static String contentUtteranceId(int cardId) => 'flashcard_content_$cardId';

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
    final onPrimary = colorScheme.onPrimary;
    final meaning = card.definitions.firstOrNull;
    final example = card.examples.firstOrNull;
    final categoryName = card.categories.firstOrNull?.localizedName(
      isArabic: isArabic,
    );
    final currentContentUtteranceId = contentUtteranceId(card.id);
    final isSpeakingContent = activeUtteranceId == currentContentUtteranceId;

    return MyCard.filled(
      width: double.infinity,
      height: double.infinity,
      color: primary,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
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
                          icon: isSpeakingContent
                              ? AppIcons.stop
                              : AppIcons.volume,
                          backgroundColor: onPrimary.withValues(
                            alpha: isSpeakingContent ? 0.24 : 0.14,
                          ),
                          iconColor: onPrimary,
                          tooltip: isSpeakingContent ? l10n.stop : l10n.listen,
                          autoLoading: false,
                          onPressed: () => onSpeak!(
                            card.englishText,
                            currentContentUtteranceId,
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
                            FlashcardBackPanel(
                              watermarkLabel: l10n.meaning,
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
                              onPrimary: onPrimary,
                              isSpeaking:
                                  activeUtteranceId ==
                                  meaningUtteranceId(card.id, meaning.id),
                              onSpeak: onSpeak == null
                                  ? null
                                  : () => onSpeak!(
                                      meaning.englishMeaning,
                                      meaningUtteranceId(card.id, meaning.id),
                                    ),
                              onCopy: _copyText,
                            ),
                          ],
                          if (example != null) ...[
                            context.verticalSpace(12),
                            FlashcardBackPanel(
                              watermarkLabel: l10n.example,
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
                              onPrimary: onPrimary,
                              isSpeaking:
                                  activeUtteranceId ==
                                  exampleUtteranceId(card.id, example.id),
                              onSpeak: onSpeak == null
                                  ? null
                                  : () => onSpeak!(
                                      example.englishSentence,
                                      exampleUtteranceId(card.id, example.id),
                                    ),
                              onCopy: _copyText,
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

  Future<void> _copyText(String text, String toastMessage) async {
    if (onCopy != null) {
      onCopy!(text);
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    ToastHelper.show(msg: toastMessage, status: ToastStatus.success);
  }
}
