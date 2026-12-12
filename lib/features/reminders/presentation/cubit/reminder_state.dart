import 'package:equatable/equatable.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';

enum ReminderStatus { loading, ready, saving }

enum ReminderFeedback {
  saved,
  disabled,
  weekdaysRequired,
  duplicateTimes,
  permissionDenied,
  noMatchingItems,
  saveError,
}

enum ReminderValidationIssue { incompleteWeekdays, duplicateTimes }

const Object _sentinel = Object();

class ReminderState extends Equatable {
  final ReminderStatus status;
  final List<CategoryEntity> categories;
  final bool isEnabled;
  final int? categoryId;
  final ContentType? type;
  final ContentRegion? region;
  final ReminderCadence cadence;
  final List<ReminderTime> times;
  final List<int> weekdays;
  final bool isSyncPending;
  final ReminderFeedback? feedback;
  final bool notifyFeedback;
  final int feedbackId;

  const ReminderState({
    this.status = ReminderStatus.loading,
    this.categories = const [],
    this.isEnabled = false,
    this.categoryId,
    this.type,
    this.region,
    this.cadence = ReminderCadence.dailyOnce,
    this.times = const [ReminderTime(hour: 9, minute: 0)],
    this.weekdays = const [],
    this.isSyncPending = false,
    this.feedback,
    this.notifyFeedback = true,
    this.feedbackId = 0,
  });

  bool get isSyncing => isSyncPending || status == ReminderStatus.saving;

  ReminderValidationIssue? get validationIssue {
    if (!isEnabled) return null;
    final settings = toSettings();
    if (!settings.hasValidWeekdays) {
      return ReminderValidationIssue.incompleteWeekdays;
    }
    if (!settings.hasValidTimes) {
      return ReminderValidationIssue.duplicateTimes;
    }
    return null;
  }

  ReminderSettings toSettings() {
    final category = selectedCategory;
    return ReminderSettings(
      isEnabled: isEnabled,
      categoryId: categoryId,
      categoryEnglishName: category?.englishName,
      categoryArabicName: category?.arabicName,
      type: type,
      region: region,
      cadence: cadence,
      times: times,
      weekdays: weekdays,
    );
  }

  CategoryEntity? get selectedCategory {
    final targetId = categoryId;
    if (targetId == null) return null;
    for (final category in categories) {
      if (category.id == targetId) return category;
    }
    return null;
  }

  ReminderState copyWith({
    ReminderStatus? status,
    List<CategoryEntity>? categories,
    bool? isEnabled,
    Object? categoryId = _sentinel,
    Object? type = _sentinel,
    Object? region = _sentinel,
    ReminderCadence? cadence,
    List<ReminderTime>? times,
    List<int>? weekdays,
    bool? isSyncPending,
    Object? feedback = _sentinel,
    bool? notifyFeedback,
    int? feedbackId,
  }) {
    return ReminderState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      isEnabled: isEnabled ?? this.isEnabled,
      categoryId: identical(categoryId, _sentinel)
          ? this.categoryId
          : categoryId as int?,
      type: identical(type, _sentinel) ? this.type : type as ContentType?,
      region: identical(region, _sentinel)
          ? this.region
          : region as ContentRegion?,
      cadence: cadence ?? this.cadence,
      times: times ?? this.times,
      weekdays: weekdays ?? this.weekdays,
      isSyncPending: isSyncPending ?? this.isSyncPending,
      feedback: identical(feedback, _sentinel)
          ? this.feedback
          : feedback as ReminderFeedback?,
      notifyFeedback: notifyFeedback ?? this.notifyFeedback,
      feedbackId: feedbackId ?? this.feedbackId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    categories,
    isEnabled,
    categoryId,
    type,
    region,
    cadence,
    times,
    weekdays,
    isSyncPending,
    feedback,
    notifyFeedback,
    feedbackId,
  ];
}
