import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/formatters/date_time_formatter.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Top summary card on [QuizReviewPage] showing score percentage, duration,
/// timestamp, repetition count, and Try Again / Attempts actions.
class QuizReviewSummaryCard extends StatelessWidget {
  final QuizAttemptEntity attempt;
  final VoidCallback? onTryAgain;
  final VoidCallback? onShowAttempts;

  const QuizReviewSummaryCard({
    super.key,
    required this.attempt,
    required this.onTryAgain,
    required this.onShowAttempts,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final primary = colorScheme.primary;
    final baseSurface = colorScheme.surfaceContainerLow;
    final pct = attempt.percentage.round();
    final scoreColor = pct >= 70
        ? extendedColors.success.color
        : (pct >= 40
              ? extendedColors.warning.color
              : extendedColors.danger.color);
    final backgroundIcon = _backgroundIconForStatus(attempt.status);

    return MyCard.bordered(
      color: Color.alphaBlend(primary.withValues(alpha: 0.08), baseSurface),
      borderColor: primary.withValues(alpha: 0.22),
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -context.setSize(10),
            top: -context.setSize(16),
            child: Transform.rotate(
              angle: -0.18,
              child: MyIcon(
                icon: backgroundIcon,
                size: context.setSize(120),
                color: primary.withValues(alpha: 0.11),
              ),
            ),
          ),
          Padding(
            padding: context.insetsAllL,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.yourScore,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
                context.verticalSpace(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$pct%',
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scoreColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    context.horizontalSpace(8),
                    Text(
                      '•',
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    context.horizontalSpace(8),
                    Text(
                      l10n.scoreOutOf(
                        attempt.correctAnswers,
                        attempt.totalQuestions,
                      ),
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                context.verticalSpace(10),
                Wrap(
                  spacing: context.spaceM,
                  runSpacing: context.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _MetaItem(
                      icon: AppIcons.time,
                      label: _formatDuration(attempt.durationSeconds),
                      textTheme: textTheme,
                      colorScheme: colorScheme,
                    ),
                    _MetaItem(
                      icon: AppIcons.calendar,
                      label: DateTimeFormatter.formatDateTime(
                        attempt.completedAt,
                      ),
                      textTheme: textTheme,
                      colorScheme: colorScheme,
                    ),
                    if (attempt.repeatCount > 0)
                      _MetaItem(
                        label: l10n.repeatedCount(attempt.repeatCount),
                        textTheme: textTheme,
                        colorScheme: colorScheme,
                      ),
                  ],
                ),
                if (onTryAgain != null || onShowAttempts != null) ...[
                  context.verticalSpace(16),
                  Wrap(
                    spacing: context.spaceS,
                    runSpacing: context.spaceS,
                    children: [
                      if (onTryAgain != null)
                        MyCard.filled(
                          color: primary,
                          borderRadius: context.brCircular,
                          padding: EdgeInsets.symmetric(
                            horizontal: context.spaceM,
                            vertical: context.spaceS,
                          ),
                          onTap: onTryAgain,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MyIcon(
                                icon: AppIcons.tryAgain,
                                color: colorScheme.onPrimary,
                                size: context.iconS,
                              ),
                              context.horizontalSpace(6),
                              Text(
                                l10n.tryAgain,
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (onShowAttempts != null)
                        MyCard.outlined(
                          borderColor: primary.withValues(alpha: 0.35),
                          borderRadius: context.brCircular,
                          padding: EdgeInsets.symmetric(
                            horizontal: context.spaceM,
                            vertical: context.spaceS,
                          ),
                          onTap: onShowAttempts,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MyIcon(
                                icon: AppIcons.repeat,
                                color: primary,
                                size: context.iconS,
                              ),
                              context.horizontalSpace(6),
                              Text(
                                l10n.attempts,
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _backgroundIconForStatus(QuizAttemptStatus status) {
    return switch (status) {
      QuizAttemptStatus.submitted => AppIcons.doneAll,
      QuizAttemptStatus.timedOut => AppIcons.time,
      QuizAttemptStatus.unknown => AppIcons.help,
    };
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

class _MetaItem extends StatelessWidget {
  final IconData? icon;
  final String label;
  final TextTheme textTheme;
  final ColorScheme colorScheme;

  const _MetaItem({
    this.icon,
    required this.label,
    required this.textTheme,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          MyIcon(
            icon: icon!,
            size: context.iconXs,
            color: colorScheme.onSurfaceVariant,
          ),
        context.horizontalSpace(4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
