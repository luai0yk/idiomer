import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';

class ReminderSettingsModel {
  static const Map<String, int> _legacyCategorySlugMap = {
    'daily_life': 1,
    'business': 2,
    'education': 3,
    'relationships': 4,
    'emotions': 5,
    'communication': 6,
    'success': 7,
    'failure': 8,
    'money': 9,
    'work': 10,
    'health': 11,
    'food': 12,
    'travel': 13,
    'time': 14,
    'weather': 15,
    'animals': 16,
    'nature': 17,
    'technology': 18,
    'decision_making': 19,
    'personality': 20,
    'law_crime': 21,
    'politics': 22,
    'sports': 23,
    'love': 24,
    'luck_fate': 25,
  };

  final bool isEnabled;
  final int? categoryId;
  final String? categoryEnglishName;
  final String? categoryArabicName;
  final ContentType? type;
  final ContentRegion? region;
  final ReminderCadence cadence;
  final List<ReminderTime> times;
  final List<int> weekdays;

  const ReminderSettingsModel({
    required this.isEnabled,
    required this.categoryId,
    this.categoryEnglishName,
    this.categoryArabicName,
    this.type,
    this.region,
    required this.cadence,
    required this.times,
    required this.weekdays,
  });

  factory ReminderSettingsModel.fromEntity(ReminderSettings entity) {
    return ReminderSettingsModel(
      isEnabled: entity.isEnabled,
      categoryId: entity.categoryId,
      categoryEnglishName: entity.categoryEnglishName,
      categoryArabicName: entity.categoryArabicName,
      type: entity.type,
      region: entity.region,
      cadence: entity.cadence,
      times: entity.times,
      weekdays: entity.weekdays,
    );
  }

  factory ReminderSettingsModel.fromJson(Map<String, dynamic> json) {
    final cadenceName = json['cadence'] as String?;
    final cadence = ReminderCadence.values.firstWhere(
      (c) => c.name == cadenceName,
      orElse: () => ReminderCadence.dailyOnce,
    );

    final rawTimes = json['times'];
    final parsedTimes = <ReminderTime>[];
    if (rawTimes is List) {
      for (final item in rawTimes) {
        if (item is Map<String, dynamic>) {
          final hour = (item['hour'] as num?)?.toInt();
          final minute = (item['minute'] as num?)?.toInt();
          if (hour != null &&
              minute != null &&
              hour >= 0 &&
              hour <= 23 &&
              minute >= 0 &&
              minute <= 59) {
            parsedTimes.add(ReminderTime(hour: hour, minute: minute));
          }
        } else if (item is Map) {
          final hour = (item['hour'] as num?)?.toInt();
          final minute = (item['minute'] as num?)?.toInt();
          if (hour != null &&
              minute != null &&
              hour >= 0 &&
              hour <= 23 &&
              minute >= 0 &&
              minute <= 59) {
            parsedTimes.add(ReminderTime(hour: hour, minute: minute));
          }
        }
      }
    }

    final resolvedTimes = parsedTimes.length == cadence.requiredTimeSlots
        ? parsedTimes
        : cadence.defaultTimes;

    final rawWeekdays = json['weekdays'];
    final parsedWeekdays = <int>[];
    if (rawWeekdays is List) {
      for (final day in rawWeekdays) {
        final d = (day as num?)?.toInt();
        if (d != null && d >= 1 && d <= 7 && !parsedWeekdays.contains(d)) {
          parsedWeekdays.add(d);
        }
      }
    }
    parsedWeekdays.sort();

    final resolvedWeekdays = cadence.isWeekly
        ? (parsedWeekdays.length == cadence.timesPerPeriod
              ? parsedWeekdays
              : cadence.defaultWeekdays)
        : const <int>[];

    final categoryId = _parseCategoryId(json['categoryId']);
    final type = _parseType(json['type']);
    final region = _parseRegion(json['region']);

    return ReminderSettingsModel(
      isEnabled: (json['isEnabled'] as bool?) ?? false,
      categoryId: categoryId,
      categoryEnglishName: json['categoryEnglishName'] as String?,
      categoryArabicName: json['categoryArabicName'] as String?,
      type: type,
      region: region,
      cadence: cadence,
      times: resolvedTimes,
      weekdays: resolvedWeekdays,
    );
  }

  static int? _parseCategoryId(Object? raw) {
    if (raw is int) return raw >= 1 ? raw : null;
    if (raw is num) {
      final value = raw.toInt();
      return value >= 1 ? value : null;
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      final parsedInt = int.tryParse(trimmed);
      if (parsedInt != null) return parsedInt >= 1 ? parsedInt : null;
      return _legacyCategorySlugMap[trimmed];
    }
    return null;
  }

  static ContentType? _parseType(Object? raw) {
    if (raw is! String) return null;
    final normalized = raw.trim().toLowerCase();
    for (final value in ContentType.values) {
      if (value.dbValue == normalized) return value;
    }
    return null;
  }

  static ContentRegion? _parseRegion(Object? raw) {
    if (raw is! String) return null;
    final normalized = raw.trim().toUpperCase();
    for (final value in ContentRegion.values) {
      if (value.dbValue == normalized) return value;
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'isEnabled': isEnabled,
      'categoryId': categoryId,
      'categoryEnglishName': categoryEnglishName,
      'categoryArabicName': categoryArabicName,
      'type': type?.dbValue,
      'region': region?.dbValue,
      'cadence': cadence.name,
      'times': times
          .map((t) => {'hour': t.hour, 'minute': t.minute})
          .toList(growable: false),
      'weekdays': weekdays,
    };
  }

  ReminderSettings toEntity() {
    return ReminderSettings(
      isEnabled: isEnabled,
      categoryId: categoryId,
      categoryEnglishName: categoryEnglishName,
      categoryArabicName: categoryArabicName,
      type: type,
      region: region,
      cadence: cadence,
      times: times,
      weekdays: weekdays,
    );
  }
}
