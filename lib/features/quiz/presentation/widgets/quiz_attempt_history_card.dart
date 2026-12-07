import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/formatters/date_time_formatter.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/shared/widgets/buttons/my_popup_menu.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

enum _AttemptMenuAction { tryAgain, attempts, delete }

class QuizAttemptHistoryCard extends StatelessWidget {
  final QuizAttemptEntity attempt;
  final VoidCallback onTap;
  final VoidCallback? onTryAgain;
  final VoidCallback? onShowAttempts;
  final VoidCallback? onDelete;

  const QuizAttemptHistoryCard({
    super.key,
    required this.attempt,
    required this.onTap,
    this.onTryAgain,
    this.onShowAttempts,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final pct = attempt.percentage.round();
    final badgeColor = pct >= 70
        ? extendedColors.success.color
        : (pct >= 40
              ? extendedColors.warning.color
              : extendedColors.danger.color);

    final durationText = _formatDurationText(attempt.durationSeconds, l10n);
    final subtitle = l10n.quizAttemptSubtitle(
      attempt.correctAnswers,
      attempt.totalQuestions,
      durationText,
    );

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: context.setSize(44),
            height: context.setSize(44),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: context.brL,
            ),
            padding: context.insetsHorizontalXxs,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$pct%',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
            ),
          ),
          context.horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateTimeFormatter.formatDateTime(attempt.completedAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                context.verticalSpace(4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (attempt.repeatCount > 0) ...[
                  context.verticalSpace(4),
                  Text(
                    l10n.repeatedCount(attempt.repeatCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onTryAgain != null ||
              (onShowAttempts != null && attempt.repeatCount > 0) ||
              onDelete != null)
            MyPopupMenu<_AttemptMenuAction>(
              items: [
                if (onTryAgain != null)
                  MyPopupMenuItem(
                    value: _AttemptMenuAction.tryAgain,
                    label: l10n.tryAgain,
                    icon: AppIcons.tryAgain,
                  ),
                if (onShowAttempts != null && attempt.repeatCount > 0)
                  MyPopupMenuItem(
                    value: _AttemptMenuAction.attempts,
                    label: l10n.quizAttemptsHistory,
                    icon: AppIcons.repeat,
                  ),
                if (onDelete != null)
                  MyPopupMenuItem(
                    value: _AttemptMenuAction.delete,
                    label: l10n.delete,
                    icon: AppIcons.delete,
                    color: extendedColors.danger.color,
                  ),
              ],
              onSelected: (action) {
                switch (action) {
                  case _AttemptMenuAction.tryAgain:
                    onTryAgain?.call();
                  case _AttemptMenuAction.attempts:
                    onShowAttempts?.call();
                  case _AttemptMenuAction.delete:
                    onDelete?.call();
                }
              },
            ),
        ],
      ),
    );
  }

  String _formatDurationText(int totalSeconds, AppLocalizations l10n) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes == 0) {
      return l10n.secondsCount(seconds);
    }
    if (seconds == 0) {
      return l10n.minutesCount(minutes);
    }
    return '${l10n.minutesCount(minutes)} ${l10n.secondsCount(seconds)}';
  }
}
