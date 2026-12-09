import 'dart:math';

import 'package:idiomer/core/services/notifications/notification_service.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/reminders/data/datasources/reminders_local_datasource.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_content_item.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';
import 'package:idiomer/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

class RemindersRepositoryImpl implements RemindersRepository {
  static const int reminderBaseNotificationId = 1000;
  static const int maxScheduledNotifications = 28;

  final RemindersLocalDataSource _localDataSource;
  final NotificationService _notificationService;
  final Random _random;

  RemindersRepositoryImpl({
    required RemindersLocalDataSource localDataSource,
    required NotificationService notificationService,
    Random? random,
  }) : _localDataSource = localDataSource,
       _notificationService = notificationService,
       _random = random ?? Random();

  @override
  ReminderSettings getReminderSettings() =>
      _localDataSource.getReminderSettings();

  @override
  Future<void> saveReminderSettings(ReminderSettings settings) =>
      _localDataSource.saveReminderSettings(settings);

  @override
  Future<List<ReminderContentItem>> getContentsForFilters({
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  }) => _localDataSource.getContentsForFilters(
    categoryId: categoryId,
    type: type,
    region: region,
  );

  @override
  Future<ReminderScheduleOutcome> applyReminderSettings(
    ReminderSettings settings, {
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    DateTime? now,
  }) async {
    if (!settings.isEnabled) {
      await _localDataSource.saveReminderSettings(settings);
      await cancelAllReminders();
      return ReminderScheduleOutcome.disabled;
    }

    if (!settings.hasFilters) {
      throw ArgumentError(
        'At least one filter (type, region, or categoryId) must be chosen before enabling reminders.',
      );
    }

    final granted = await _notificationService.requestPermissions();
    if (!granted) {
      return ReminderScheduleOutcome.permissionDenied;
    }

    final items = await _localDataSource.getContentsForFilters(
      categoryId: settings.categoryId,
      type: settings.type,
      region: settings.region,
    );
    if (items.isEmpty) {
      return ReminderScheduleOutcome.noMatchingItems;
    }

    await _localDataSource.saveReminderSettings(settings);
    await _scheduleForItems(
      settings: settings,
      items: items,
      showTranslation: showTranslation,
      channelName: channelName,
      channelDescription: channelDescription,
      now: now ?? DateTime.now(),
    );

    return ReminderScheduleOutcome.scheduled;
  }

  @override
  Future<void> syncScheduledNotifications({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    DateTime? now,
  }) async {
    final settings = _localDataSource.getReminderSettings();
    if (!settings.isEnabled ||
        !settings.hasFilters ||
        !settings.hasValidTimes ||
        !settings.hasValidWeekdays) {
      await cancelAllReminders();
      return;
    }

    final items = await _localDataSource.getContentsForFilters(
      categoryId: settings.categoryId,
      type: settings.type,
      region: settings.region,
    );
    if (items.isEmpty) {
      await cancelAllReminders();
      return;
    }

    await _scheduleForItems(
      settings: settings,
      items: items,
      showTranslation: showTranslation,
      channelName: channelName,
      channelDescription: channelDescription,
      now: now ?? DateTime.now(),
    );
  }

  @override
  Future<void> cancelAllReminders() {
    return _notificationService.cancelRange(
      startId: reminderBaseNotificationId,
      count: maxScheduledNotifications,
    );
  }

  Future<void> _scheduleForItems({
    required ReminderSettings settings,
    required List<ReminderContentItem> items,
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    required DateTime now,
  }) async {
    await cancelAllReminders();

    final occurrences = buildUpcomingOccurrences(
      settings: settings,
      now: now,
      maxCount: maxScheduledNotifications,
    );
    if (occurrences.isEmpty) return;

    final pickedItems = _pickItemsForOccurrences(
      items: items,
      count: occurrences.length,
    );

    for (int i = 0; i < occurrences.length; i++) {
      final item = pickedItems[i];
      final body = formatNotificationBody(
        item,
        showTranslation: showTranslation,
      );
      await _notificationService.scheduleNotification(
        id: reminderBaseNotificationId + i,
        title: item.englishText.trim(),
        body: body,
        scheduledAt: occurrences[i],
        channelName: channelName,
        channelDescription: channelDescription,
        payload: item.id.toString(),
      );
    }
  }

  List<ReminderContentItem> _pickItemsForOccurrences({
    required List<ReminderContentItem> items,
    required int count,
  }) {
    final result = <ReminderContentItem>[];
    var pool = List<ReminderContentItem>.from(items)..shuffle(_random);
    var poolIndex = 0;
    int? lastId;

    while (result.length < count) {
      if (poolIndex >= pool.length) {
        pool = List<ReminderContentItem>.from(items)..shuffle(_random);
        if (pool.length > 1 && pool.first.id == lastId) {
          final swap = pool.removeAt(0);
          pool.add(swap);
        }
        poolIndex = 0;
      }

      final next = pool[poolIndex++];
      result.add(next);
      lastId = next.id;
    }

    return result;
  }

  static String formatNotificationBody(
    ReminderContentItem item, {
    required bool showTranslation,
  }) {
    final meaning = item.englishMeaning.trim();
    final arabic = item.arabicText.trim();

    final example = HighlightedMarkupText.stripMarkers(
      item.englishExample ?? '',
    ).trim();

    final detailText = meaning.isNotEmpty ? meaning : example;

    if (showTranslation && arabic.isNotEmpty && detailText.isNotEmpty) {
      return '$arabic\n$detailText';
    }

    if (showTranslation && arabic.isNotEmpty) {
      return arabic;
    }

    if (detailText.isNotEmpty) {
      return detailText;
    }

    return item.englishText.trim();
  }

  /// Generates chronological upcoming notification timestamps strictly after
  /// [now] according to [settings.cadence], [settings.times], and
  /// [settings.weekdays].
  static List<DateTime> buildUpcomingOccurrences({
    required ReminderSettings settings,
    required DateTime now,
    int maxCount = maxScheduledNotifications,
  }) {
    if (maxCount <= 0 || settings.times.isEmpty) return const [];

    final sortedTimes = List<ReminderTime>.from(settings.times)..sort();
    final occurrences = <DateTime>[];

    if (settings.cadence.isDaily) {
      for (int dayOffset = 0; occurrences.length < maxCount; dayOffset++) {
        final date = DateTime(now.year, now.month, now.day + dayOffset);
        for (final time in sortedTimes) {
          final candidate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
          if (candidate.isAfter(now)) {
            occurrences.add(candidate);
            if (occurrences.length >= maxCount) break;
          }
        }
      }
      return occurrences;
    }

    final allowedWeekdays = settings.weekdays
        .where((d) => d >= 1 && d <= 7)
        .toSet();
    if (allowedWeekdays.isEmpty) return const [];

    final reminderTime = sortedTimes.first;
    // Cap scan to 365 days to guarantee termination even with sparse schedules.
    for (
      int dayOffset = 0;
      dayOffset < 365 && occurrences.length < maxCount;
      dayOffset++
    ) {
      final date = DateTime(now.year, now.month, now.day + dayOffset);
      if (!allowedWeekdays.contains(date.weekday)) continue;

      final candidate = DateTime(
        date.year,
        date.month,
        date.day,
        reminderTime.hour,
        reminderTime.minute,
      );
      if (candidate.isAfter(now)) {
        occurrences.add(candidate);
      }
    }

    return occurrences;
  }
}
