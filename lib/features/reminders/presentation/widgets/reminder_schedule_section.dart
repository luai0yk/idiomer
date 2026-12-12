import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';
import 'package:idiomer/features/reminders/presentation/utils/reminder_summary_formatter.dart';
import 'package:idiomer/shared/widgets/animations/my_animated_fade_switcher.dart';
import 'package:idiomer/shared/widgets/cards/expandable_option_card.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/cards/my_section_card.dart';
import 'package:idiomer/shared/widgets/chips/animated_chip.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/pickers/my_date_time_picker.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';

class ReminderScheduleSection extends StatelessWidget {
  final ReminderCadence cadence;
  final List<ReminderTime> times;
  final List<int> weekdays;
  final bool enabled;
  final ValueChanged<ReminderFrequency> onFrequencyChanged;
  final ValueChanged<int> onTimesPerPeriodChanged;
  final ValueChanged<int> onWeekdayToggled;
  final void Function(int index, ReminderTime time) onTimeChanged;

  const ReminderScheduleSection({
    super.key,
    required this.cadence,
    required this.times,
    required this.weekdays,
    this.enabled = true,
    required this.onFrequencyChanged,
    required this.onTimesPerPeriodChanged,
    required this.onWeekdayToggled,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final isWeekly = cadence.isWeekly;

    return MySectionCard(
      title: l10n.schedule,
      color: Colors.transparent,
      children: [
        ExpandableOptionCard<ReminderFrequency>(
          enabled: enabled,
          icon: AppIcons.repeat,
          iconColor: colorScheme.primary,
          title: l10n.repeat,
          selectedLabel: isWeekly ? l10n.weekly : l10n.daily,
          selectedValue: cadence.frequency,
          options: [
            OptionCardItem(
              value: ReminderFrequency.daily,
              label: l10n.daily,
              icon: AppIcons.sun,
            ),
            OptionCardItem(
              value: ReminderFrequency.weekly,
              label: l10n.weekly,
              icon: AppIcons.calendar,
            ),
          ],
          onSelect: onFrequencyChanged,
        ),
        context.verticalSpace(10),
        ExpandableOptionCard<int>(
          enabled: enabled,
          icon: AppIcons.oneTwoThree,
          iconColor: extendedColors.warning.color,
          title: isWeekly ? l10n.timesPerWeek : l10n.timesPerDay,
          selectedLabel: _timesPerPeriodLabel(l10n, cadence.timesPerPeriod),
          selectedValue: cadence.timesPerPeriod,
          options: [
            OptionCardItem(
              value: 1,
              label: l10n.once,
              icon: AppIcons.notifications,
            ),
            OptionCardItem(
              value: 2,
              label: l10n.twice,
              icon: AppIcons.notifications,
            ),
            if (isWeekly)
              OptionCardItem(
                value: 3,
                label: l10n.threeTimes,
                icon: AppIcons.notifications,
              ),
          ],
          onSelect: onTimesPerPeriodChanged,
        ),
        AnimatedSize(
          duration: AppDurations.fast,
          curve: Curves.easeInOutCubic,
          child: MyAnimatedFadeSwitcher(
            child: isWeekly
                ? Padding(
                    key: const ValueKey('weekday_selector'),
                    padding: EdgeInsets.only(top: context.setSize(10)),
                    child: _WeekdaySelector(
                      enabled: enabled,
                      requiredCount: cadence.timesPerPeriod,
                      selectedWeekdays: weekdays,
                      onToggleWeekday: onWeekdayToggled,
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('no_weekdays')),
          ),
        ),
        context.verticalSpace(10),
        for (int i = 0; i < times.length; i++) ...[
          if (i > 0) context.verticalSpace(10),
          _ReminderTimeTile(
            enabled: enabled,
            title: _timeTileTitle(l10n, i),
            time: times[i],
            badgeColor: i == 0
                ? extendedColors.info.color
                : extendedColors.warning.color,
            onTap: enabled
                ? () => _openTimePicker(context, i, _timeTileTitle(l10n, i))
                : null,
          ),
        ],
      ],
    );
  }

  String _timesPerPeriodLabel(AppLocalizations l10n, int count) {
    return switch (count) {
      1 => l10n.once,
      2 => l10n.twice,
      _ => l10n.threeTimes,
    };
  }

  String _timeTileTitle(AppLocalizations l10n, int index) {
    if (cadence == ReminderCadence.dailyTwice) {
      return index == 0 ? l10n.firstReminder : l10n.secondReminder;
    }
    return l10n.reminderTime;
  }

  void _openTimePicker(BuildContext context, int index, String title) {
    MyDateTimePicker.show(
      context: context,
      mode: MyDateBottomPickerMode.time,
      title: title,
      initialDate: times[index].toTodayDateTime(),
      onDateChanged: (picked) {
        onTimeChanged(
          index,
          ReminderTime(hour: picked.hour, minute: picked.minute),
        );
      },
    );
  }
}

class _WeekdaySelector extends StatelessWidget {
  final bool enabled;
  final int requiredCount;
  final List<int> selectedWeekdays;
  final ValueChanged<int> onToggleWeekday;

  const _WeekdaySelector({
    this.enabled = true,
    required this.requiredCount,
    required this.selectedWeekdays,
    required this.onToggleWeekday,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final extendedColors = context.extendedColors;

    final isSatisfied = selectedWeekdays.length == requiredCount;

    return ExcludeFocus(
      excluding: !enabled,
      child: IgnorePointer(
        ignoring: !enabled,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.5,
          duration: AppDurations.fast,
          child: MyCard.filled(
            color: colorScheme.surfaceContainer,
            borderRadius: context.brXl,
            padding: context.insetsAllM,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.selectWeekdaysCount(
                    requiredCount,
                    selectedWeekdays.length,
                  ),
                  style: textTheme.labelLarge?.copyWith(
                    color: isSatisfied
                        ? colorScheme.onSurfaceVariant
                        : extendedColors.warning.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                context.verticalSpace(10),
                Wrap(
                  spacing: context.spaceS,
                  runSpacing: context.spaceS,
                  children: [
                    for (
                      int day = DateTime.monday;
                      day <= DateTime.sunday;
                      day++
                    )
                      AnimatedChip(
                        text: ReminderSummaryFormatter.formatWeekdayShort(day),
                        isSelected: selectedWeekdays.contains(day),
                        onTap: () => onToggleWeekday(day),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderTimeTile extends StatelessWidget {
  final bool enabled;
  final String title;
  final ReminderTime time;
  final Color badgeColor;
  final VoidCallback? onTap;

  const _ReminderTimeTile({
    this.enabled = true,
    required this.title,
    required this.time,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return MyCard.filled(
      color: colorScheme.surfaceContainer,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: MyListTile(
        leading: IconBadge(icon: AppIcons.time, color: badgeColor),
        borderRadius: context.brXl,
        title: title,
        subtitle: ReminderSummaryFormatter.formatTime(time),
        subtitleStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
        trailingIcon: AppIcons.arrowForward(context),
        enabled: enabled,
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
