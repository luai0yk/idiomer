import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_content_item.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';

enum ReminderScheduleOutcome {
  scheduled,
  disabled,
  permissionDenied,
  noMatchingItems,
}

abstract interface class RemindersRepository {
  ReminderSettings getReminderSettings();

  Future<void> saveReminderSettings(ReminderSettings settings);

  Future<List<ReminderContentItem>> getContentsForFilters({
    int? categoryId,
    ContentType? type,
    ContentRegion? region,
  });

  Future<ReminderScheduleOutcome> applyReminderSettings(
    ReminderSettings settings, {
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    DateTime? now,
  });

  Future<void> syncScheduledNotifications({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    DateTime? now,
  });

  Future<void> cancelAllReminders();
}
