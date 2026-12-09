import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// Read-only question breakdown card on [QuizReviewPage] highlighting the
/// correct option and any wrong selection.
class QuizReviewQuestionCard extends StatelessWidget {
  final int index;
  final int total;
  final QuizReviewItemEntity item;

  const QuizReviewQuestionCard({
    super.key,
    required this.index,
    required this.total,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final successColor = extendedColors.success.color;
    final dangerColor = extendedColors.danger.color;
    final isCorrect = item.isCorrect;
    final statusColor = isCorrect ? successColor : dangerColor;
    final question = item.question;

    return MyCard.bordered(
      color: colorScheme.surfaceContainerLow,
      borderColor: statusColor.withValues(alpha: 0.35),
      borderRadius: context.brXl,
      padding: context.insetsAllL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.questionProgress(index, total),
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (item.isUnanswered) ...[
                MyCard.filled(
                  color: dangerColor.withValues(alpha: 0.12),
                  borderRadius: context.brCircular,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.spaceS,
                    vertical: context.spaceXxs,
                  ),
                  child: Text(
                    l10n.unanswered,
                    style: textTheme.labelSmall?.copyWith(
                      color: dangerColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                context.horizontalSpace(6),
              ],
              MyIcon(
                icon: isCorrect ? AppIcons.checkCircle : AppIcons.error,
                color: statusColor,
                size: context.iconM,
              ),
            ],
          ),
          context.verticalSpace(8),
          HighlightedMarkupText(
            question.englishMeaning,
            textDirection: TextDirection.ltr,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
              height: 1.35,
            ),
          ),
          context.verticalSpace(12),
          for (int i = 0; i < question.options.length; i++) ...[
            if (i > 0) context.verticalSpace(8),
            _buildOptionRow(
              context,
              question.options[i].contentId,
              question.options[i].englishText,
              textTheme: textTheme,
              colorScheme: colorScheme,
              successColor: successColor,
              dangerColor: dangerColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionRow(
    BuildContext context,
    int optionContentId,
    String text, {
    required TextTheme textTheme,
    required ColorScheme colorScheme,
    required Color successColor,
    required Color dangerColor,
  }) {
    final isCorrectOption = optionContentId == item.question.correctContentId;
    final isSelectedOption = optionContentId == item.selectedContentId;

    Color bgColor = colorScheme.surface;
    Color borderColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    Color textColor = colorScheme.onSurface;
    IconData? trailingIcon;

    if (isCorrectOption) {
      bgColor = successColor.withValues(alpha: 0.12);
      borderColor = successColor;
      textColor = successColor;
      trailingIcon = AppIcons.checkCircle;
    } else if (isSelectedOption) {
      bgColor = dangerColor.withValues(alpha: 0.12);
      borderColor = dangerColor;
      textColor = dangerColor;
      trailingIcon = AppIcons.error;
    }

    // Read-only card: intentionally provides no onTap so taken answers cannot be edited.
    return MyCard.bordered(
      color: bgColor,
      borderColor: borderColor,
      borderRadius: context.brL,
      padding: context.insetsAllM,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                textDirection: TextDirection.ltr,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: (isCorrectOption || isSelectedOption)
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              context.horizontalSpace(8),
              MyIcon(icon: trailingIcon, color: textColor, size: context.iconS),
            ],
          ],
        ),
      ),
    );
  }
}
