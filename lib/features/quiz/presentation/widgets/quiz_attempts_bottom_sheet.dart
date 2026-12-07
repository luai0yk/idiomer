import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/formatters/date_time_formatter.dart';
import 'package:idiomer/core/utils/helpers/ui/bottom_sheet_helper.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_log_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';

class QuizAttemptsBottomSheet extends StatelessWidget {
  final List<QuizAttemptLogEntity> logs;

  const QuizAttemptsBottomSheet({super.key, required this.logs});

  static Future<void> show(
    BuildContext context, {
    required List<QuizAttemptLogEntity> logs,
  }) {
    final l10n = context.l10n;
    return BottomSheetHelper.show<void>(
      child: MyBottomSheet(
        title: l10n.quizAttemptsHistory,
        padding: EdgeInsets.zero,
        child: QuizAttemptsBottomSheet(logs: logs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    if (logs.isEmpty) {
      return Padding(
        padding: context.insetsAllL,
        child: MyEmptyState(
          icon: AppIcons.help,
          title: l10n.noData,
          subtitle: l10n.noDataSubtitle,
          size: MyEmptyStateSize.small,
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        context.spaceM,
        context.spaceXs,
        context.spaceM,
        context.spaceL,
      ),
      itemCount: logs.length,
      separatorBuilder: (_, _) => context.verticalSpace(10),
      itemBuilder: (context, index) {
        final log = logs[index];
        final isLatest = index == 0 && logs.length > 1;
        final pct = log.percentage.round();
        final badgeColor = pct >= 70
            ? extendedColors.success.color
            : (pct >= 40
                  ? extendedColors.warning.color
                  : extendedColors.danger.color);
        final subtitle = l10n.quizAttemptSubtitle(
          log.correctAnswers,
          log.totalQuestions,
          _formatDurationText(log.durationSeconds, l10n),
        );
        final statusIcon = switch (log.status) {
          QuizAttemptStatus.submitted => AppIcons.doneAll,
          QuizAttemptStatus.timedOut => AppIcons.time,
          QuizAttemptStatus.unknown => null,
        };

        return MyCard.filled(
          borderRadius: context.brXl,
          padding: context.insetsAllM,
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
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.attemptNumberLabel(log.attemptNumber),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (isLatest) ...[
                          context.horizontalSpace(6),
                          Text(
                            l10n.latestBadge,
                            style: textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    context.verticalSpace(3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    context.verticalSpace(2),
                    Text(
                      DateTimeFormatter.formatDateTime(log.completedAt),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (statusIcon != null) ...[
                context.horizontalSpace(8),
                MyIcon(
                  icon: statusIcon,
                  size: context.iconM,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        );
      },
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
