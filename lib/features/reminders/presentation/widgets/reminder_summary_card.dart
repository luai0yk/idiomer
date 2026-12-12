import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_state.dart';
import 'package:idiomer/features/reminders/presentation/utils/reminder_summary_formatter.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

class ReminderSummaryCard extends StatelessWidget {
  final ReminderSettings settings;
  final CategoryEntity? category;
  final ReminderValidationIssue? validationIssue;
  final bool isSyncing;

  const ReminderSummaryCard({
    super.key,
    required this.settings,
    required this.category,
    this.validationIssue,
    this.isSyncing = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final extendedColors = context.extendedColors;

    final isEnabled = settings.isEnabled;
    final hasWarning = isEnabled && validationIssue != null;
    final isReady = isEnabled && !hasWarning;

    final Color accentColor;
    final Color backgroundColor;
    final Color borderColor;
    if (hasWarning) {
      accentColor = extendedColors.warning.color;
      backgroundColor = extendedColors.warning.colorContainer.withValues(
        alpha: 0.35,
      );
      borderColor = extendedColors.warning.color.withValues(alpha: 0.45);
    } else if (isReady) {
      accentColor = colorScheme.primary;
      backgroundColor = colorScheme.primary.withValues(alpha: 0.08);
      borderColor = colorScheme.primary.withValues(alpha: 0.28);
    } else {
      accentColor = colorScheme.onSurfaceVariant;
      backgroundColor = colorScheme.surfaceContainerLow;
      borderColor = colorScheme.outlineVariant.withValues(alpha: 0.4);
    }

    final summary = switch (validationIssue) {
      ReminderValidationIssue.incompleteWeekdays =>
        l10n.reminderWeekdaysRequiredError(settings.cadence.timesPerPeriod),
      ReminderValidationIssue.duplicateTimes =>
        l10n.reminderDuplicateTimesError,
      null => ReminderSummaryFormatter.formatScheduleSummary(
        context,
        settings: settings,
        category: category,
      ),
    };

    final String? statusLabel = !isEnabled || hasWarning
        ? null
        : (isSyncing ? l10n.reminderUpdating : l10n.reminderActive);

    return MyCard.bordered(
      color: backgroundColor,
      borderColor: borderColor,
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyIcon(
            icon: hasWarning ? AppIcons.warning : AppIcons.notifications,
            color: accentColor,
            size: context.iconM,
          ),
          context.horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.reminderSummary,
                        style: textTheme.labelLarge?.copyWith(
                          color: isEnabled
                              ? accentColor
                              : colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (statusLabel != null) ...[
                      context.horizontalSpace(8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.spaceS,
                          vertical: context.spaceXxs,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (isSyncing
                                      ? colorScheme.onSurfaceVariant
                                      : extendedColors.success.color)
                                  .withValues(alpha: 0.14),
                          borderRadius: context.brCircular,
                        ),
                        child: Text(
                          statusLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: isSyncing
                                ? colorScheme.onSurfaceVariant
                                : extendedColors.success.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                context.verticalSpace(4),
                Text(
                  summary,
                  style: textTheme.bodySmall?.copyWith(
                    color: hasWarning
                        ? extendedColors.warning.color
                        : colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
