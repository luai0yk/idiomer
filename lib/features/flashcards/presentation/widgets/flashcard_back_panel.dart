import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// Frosted meaning or example panel displayed on the back of a study flashcard.
class FlashcardBackPanel extends StatelessWidget {
  final String watermarkLabel;
  final String englishText;
  final String? arabicText;
  final String copyValue;
  final bool italicEnglish;
  final double fillAlpha;
  final Color onPrimary;
  final bool isSpeaking;
  final VoidCallback? onSpeak;
  final void Function(String text, String toastMessage) onCopy;

  const FlashcardBackPanel({
    super.key,
    required this.watermarkLabel,
    required this.englishText,
    required this.arabicText,
    required this.copyValue,
    required this.italicEnglish,
    required this.fillAlpha,
    required this.onPrimary,
    required this.isSpeaking,
    required this.onSpeak,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final fontStyle = italicEnglish ? FontStyle.italic : FontStyle.normal;
    final highlightColor = onPrimary.withValues(alpha: 0.7);
    final hasArabic = arabicText != null && arabicText!.trim().isNotEmpty;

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
                _buildEnglishControlsRow(
                  context,
                  l10n,
                  textTheme,
                  fontStyle,
                  highlightColor,
                ),
                if (hasArabic) ...[
                  context.verticalSpace(6),
                  HighlightedMarkupText(
                    arabicText!,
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

  Widget _buildEnglishControlsRow(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme textTheme,
    FontStyle fontStyle,
    Color highlightColor,
  ) {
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
                  iconColor: onPrimary,
                  tooltip: isSpeaking ? l10n.stop : l10n.listen,
                  autoLoading: false,
                  onPressed: onSpeak,
                ),
              MyIconButton.ghost(
                icon: AppIcons.copy,
                iconSize: context.iconS,
                buttonSize: context.setSize(24),
                iconColor: onPrimary,
                tooltip: l10n.copy,
                onPressed: () => onCopy(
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
    );
  }
}
