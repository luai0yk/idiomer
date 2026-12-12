import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_cubit.dart';
import 'package:idiomer/features/reminders/presentation/cubit/reminder_state.dart';
import 'package:idiomer/features/reminders/presentation/widgets/reminder_filter_card.dart';
import 'package:idiomer/features/reminders/presentation/widgets/reminder_schedule_section.dart';
import 'package:idiomer/features/reminders/presentation/widgets/reminder_summary_card.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/content/content_filter_sheet.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/tiles/my_switch_tile.dart';

class ReminderPage extends StatelessWidget {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    return BlocConsumer<ReminderCubit, ReminderState>(
      listenWhen: (prev, curr) =>
          prev.feedbackId != curr.feedbackId && curr.notifyFeedback,
      listener: _handleFeedback,
      builder: (context, state) {
        final cubit = context.read<ReminderCubit>();

        return PopScope(
          canPop: !state.isSyncing,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            await cubit.flushPendingSave();
            if (!context.mounted) return;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            });
            WidgetsBinding.instance.ensureVisualUpdate();
          },
          child: Scaffold(
            backgroundColor: colorScheme.surface,
            body: ScrollUnderHeaderColumn(
              headerBuilder: (context, showBottomBorder) => MyGradientHeader(
                title: l10n.learningReminder,
                withLeading: true,
                showBottomBorder: showBottomBorder,
              ),
              body: state.status == ReminderStatus.loading
                  ? Center(child: MyLoadingState(label: l10n.loading))
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        context.spaceM,
                        context.spaceS,
                        context.spaceM,
                        context.spaceXl,
                      ),
                      children: [
                        MyCard.filled(
                          color: colorScheme.surfaceContainer,
                          borderRadius: context.brXl,
                          padding: EdgeInsets.zero,
                          child: MySwitchTile(
                            title: l10n.enableReminder,
                            subtitle: l10n.enableReminderSubtitle,
                            value: state.isEnabled,
                            secondary: IconBadge(
                              icon: AppIcons.notifications,
                              color: state.isEnabled
                                  ? extendedColors.success.color
                                  : colorScheme.onSurfaceVariant,
                            ),
                            onChanged: (value) async {
                              final showTranslation =
                                  SettingsHelper.readShowTranslation(context);
                              if (value) {
                                cubit.setEnabled(true);
                                await cubit.save(
                                  showTranslation: showTranslation,
                                  channelName: l10n.learningReminders,
                                  channelDescription:
                                      l10n.reminderChannelDescription,
                                  notifyUser: true,
                                );
                              } else {
                                cubit.setEnabled(false);
                                await cubit.disableIfCurrentlyScheduled(
                                  showTranslation: showTranslation,
                                  channelName: l10n.learningReminders,
                                  channelDescription:
                                      l10n.reminderChannelDescription,
                                );
                              }
                            },
                          ),
                        ),
                        context.verticalSpace(12),
                        ReminderFilterCard(
                          selectedCategory: state.selectedCategory,
                          selectedType: state.type,
                          selectedRegion: state.region,
                          enabled: state.isEnabled,
                          onTap: () => _openFilterPicker(context, state),
                        ),
                        context.verticalSpace(20),
                        ReminderScheduleSection(
                          cadence: state.cadence,
                          times: state.times,
                          weekdays: state.weekdays,
                          enabled: state.isEnabled,
                          onFrequencyChanged: (frequency) {
                            final prev = cubit.state;
                            cubit.changeFrequency(frequency);
                            if (cubit.state != prev) {
                              _scheduleSync(context);
                            }
                          },
                          onTimesPerPeriodChanged: (count) {
                            final prev = cubit.state;
                            cubit.changeTimesPerPeriod(count);
                            if (cubit.state != prev) {
                              _scheduleSync(context);
                            }
                          },
                          onWeekdayToggled: (weekday) {
                            final prev = cubit.state;
                            cubit.toggleWeekday(weekday);
                            if (cubit.state != prev) {
                              _scheduleSync(context);
                            }
                          },
                          onTimeChanged: (index, time) {
                            final prev = cubit.state;
                            cubit.updateTimeAt(index, time);
                            if (cubit.state != prev) {
                              _scheduleSync(context);
                            }
                          },
                        ),
                        context.verticalSpace(20),
                        ReminderSummaryCard(
                          settings: state.toSettings(),
                          category: state.selectedCategory,
                          validationIssue: state.validationIssue,
                          isSyncing: state.isSyncing,
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  void _scheduleSync(BuildContext context, {bool? showTranslation}) {
    final l10n = context.l10n;
    context.read<ReminderCubit>().scheduleDebouncedSync(
      showTranslation:
          showTranslation ?? SettingsHelper.readShowTranslation(context),
      channelName: l10n.learningReminders,
      channelDescription: l10n.reminderChannelDescription,
    );
  }

  Future<void> _openFilterPicker(BuildContext context, ReminderState state) {
    final cubit = context.read<ReminderCubit>();
    final l10n = context.l10n;
    final showTranslation = SettingsHelper.readShowTranslation(context);

    return ContentFilterSheet.show(
      context,
      categories: state.categories,
      selectedCategoryId: state.categoryId,
      includeAllOption: true,
      showTypeFilter: true,
      selectedType: state.type,
      showRegionFilter: true,
      selectedRegion: state.region,
      onApply: (categoryId, type, region) {
        final prev = cubit.state;
        cubit.applyFilters(categoryId, type, region);
        if (cubit.state != prev && cubit.state.isEnabled) {
          cubit.scheduleDebouncedSync(
            showTranslation: showTranslation,
            channelName: l10n.learningReminders,
            channelDescription: l10n.reminderChannelDescription,
          );
        }
      },
    );
  }

  void _handleFeedback(BuildContext context, ReminderState state) {
    final feedback = state.feedback;
    if (feedback == null) return;

    final l10n = context.l10n;
    final (String msg, ToastStatus status) = _resolveFeedbackToast(
      l10n,
      feedback,
      state.cadence.timesPerPeriod,
    );
    ToastHelper.show(msg: msg, status: status, position: ToastPosition.top);
  }

  (String, ToastStatus) _resolveFeedbackToast(
    AppLocalizations l10n,
    ReminderFeedback feedback,
    int requiredWeekdays,
  ) {
    return switch (feedback) {
      ReminderFeedback.saved => (l10n.reminderScheduled, ToastStatus.success),
      ReminderFeedback.disabled => (l10n.reminderTurnedOff, ToastStatus.info),
      ReminderFeedback.weekdaysRequired => (
        l10n.reminderWeekdaysRequiredError(requiredWeekdays),
        ToastStatus.warning,
      ),
      ReminderFeedback.duplicateTimes => (
        l10n.reminderDuplicateTimesError,
        ToastStatus.warning,
      ),
      ReminderFeedback.permissionDenied => (
        l10n.reminderPermissionDenied,
        ToastStatus.danger,
      ),
      ReminderFeedback.noMatchingItems => (
        l10n.reminderNoMatchingItems,
        ToastStatus.warning,
      ),
      ReminderFeedback.saveError => (
        l10n.somethingWentWrong,
        ToastStatus.danger,
      ),
    };
  }
}
