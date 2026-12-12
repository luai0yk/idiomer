import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/content/domain/usecases/watch_categories_usecase.dart';
import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';
import 'package:idiomer/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:idiomer/features/reminders/domain/usecases/get_reminder_settings_usecase.dart';
import 'package:idiomer/features/reminders/domain/usecases/save_and_schedule_reminder_usecase.dart';

import 'reminder_state.dart';

class ReminderCubit extends Cubit<ReminderState> {
  static const Duration _syncDebounceDuration = Duration(milliseconds: 350);

  final GetReminderSettingsUseCase _getSettings;
  final SaveAndScheduleReminderUseCase _saveAndSchedule;
  final WatchCategoriesUseCase _watchCategories;

  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  Timer? _debounceTimer;
  ({bool showTranslation, String channelName, String channelDescription})?
  _pendingDebounceParams;
  ({
    bool showTranslation,
    String channelName,
    String channelDescription,
    bool notifyUser,
  })?
  _pendingSaveParams;
  bool _isSaving = false;
  Completer<void>? _activeSaveCompleter;

  ReminderCubit({
    required GetReminderSettingsUseCase getSettings,
    required SaveAndScheduleReminderUseCase saveAndSchedule,
    required WatchCategoriesUseCase watchCategories,
  }) : _getSettings = getSettings,
       _saveAndSchedule = saveAndSchedule,
       _watchCategories = watchCategories,
       super(const ReminderState());

  void load() {
    final settings = _getSettings();
    emit(
      state.copyWith(
        status: ReminderStatus.ready,
        isEnabled: settings.isEnabled,
        categoryId: settings.categoryId,
        type: settings.type,
        region: settings.region,
        cadence: settings.cadence,
        times: settings.times,
        weekdays: settings.weekdays,
        isSyncPending: false,
      ),
    );

    _categoriesSub?.cancel();
    _categoriesSub = _watchCategories().listen(
      (categories) {
        if (isClosed) return;
        emit(state.copyWith(categories: categories));
      },
      onError: (_, _) {
        if (isClosed) return;
        emit(state.copyWith(status: ReminderStatus.ready));
      },
    );
  }

  void setEnabled(bool enabled) {
    emit(state.copyWith(isEnabled: enabled));
  }

  void selectCategory(int? categoryId) {
    emit(state.copyWith(categoryId: categoryId));
  }

  void selectType(ContentType? type) {
    emit(state.copyWith(type: type));
  }

  void selectRegion(ContentRegion? region) {
    emit(state.copyWith(region: region));
  }

  void applyFilters(int? categoryId, ContentType? type, ContentRegion? region) {
    emit(state.copyWith(categoryId: categoryId, type: type, region: region));
  }

  void clearFilters() {
    emit(state.copyWith(categoryId: null, type: null, region: null));
  }

  void changeFrequency(ReminderFrequency frequency) {
    if (frequency == state.cadence.frequency) return;

    final nextCadence = frequency == ReminderFrequency.daily
        ? ReminderCadence.dailyOnce
        : ReminderCadence.weeklyOnce;
    final baseTime = state.times.isNotEmpty
        ? state.times.first
        : const ReminderTime(hour: 9, minute: 0);

    emit(
      state.copyWith(
        cadence: nextCadence,
        times: [baseTime],
        weekdays: nextCadence.defaultWeekdays,
      ),
    );
  }

  void changeTimesPerPeriod(int count) {
    final nextCadence = ReminderCadence.fromFrequencyAndCount(
      state.cadence.frequency,
      count,
    );
    if (nextCadence == state.cadence) return;

    final firstTime = state.times.isNotEmpty
        ? state.times.first
        : const ReminderTime(hour: 9, minute: 0);

    final List<ReminderTime> nextTimes;
    if (nextCadence == ReminderCadence.dailyTwice) {
      if (state.times.length >= 2) {
        nextTimes = state.times.take(2).toList();
      } else {
        final secondDefault = firstTime.hour < 18
            ? const ReminderTime(hour: 20, minute: 0)
            : const ReminderTime(hour: 9, minute: 0);
        nextTimes = [firstTime, secondDefault];
      }
    } else {
      nextTimes = [firstTime];
    }

    final List<int> nextWeekdays;
    if (nextCadence.isWeekly) {
      final requiredCount = nextCadence.timesPerPeriod;
      final merged = <int>[...state.weekdays];
      for (final fallback in nextCadence.defaultWeekdays) {
        if (merged.length >= requiredCount) break;
        if (!merged.contains(fallback)) {
          merged.add(fallback);
        }
      }
      nextWeekdays = (merged.take(requiredCount).toList()..sort());
    } else {
      nextWeekdays = const [];
    }

    emit(
      state.copyWith(
        cadence: nextCadence,
        times: nextTimes,
        weekdays: nextWeekdays,
      ),
    );
  }

  void toggleWeekday(int weekday) {
    if (!state.cadence.isWeekly || weekday < 1 || weekday > 7) return;

    if (state.cadence == ReminderCadence.weeklyOnce) {
      if (state.weekdays.length == 1 && state.weekdays.first == weekday) {
        return;
      }
      emit(state.copyWith(weekdays: [weekday]));
      return;
    }

    final requiredCount = state.cadence.timesPerPeriod;
    final next = List<int>.from(state.weekdays);
    if (next.contains(weekday)) {
      next.remove(weekday);
    } else {
      if (next.length >= requiredCount) {
        // Replace the earliest-ordered selection so users can switch days in one tap.
        next.removeAt(0);
      }
      next.add(weekday);
      next.sort();
    }

    emit(state.copyWith(weekdays: next));
  }

  void updateTimeAt(int index, ReminderTime time) {
    if (index < 0 || index >= state.times.length) return;
    if (state.times[index] == time) return;
    final next = List<ReminderTime>.from(state.times);
    next[index] = time;
    emit(state.copyWith(times: next));
  }

  /// Schedules a quiet debounced sync after option edits while reminders are
  /// enabled, avoiding repeated OS rescheduling and toast spam during rapid taps.
  void scheduleDebouncedSync({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
  }) {
    _debounceTimer?.cancel();

    if (!state.isEnabled || state.validationIssue != null) {
      _pendingDebounceParams = null;
      if (state.isSyncPending) {
        emit(state.copyWith(isSyncPending: false));
      }
      return;
    }

    _pendingDebounceParams = (
      showTranslation: showTranslation,
      channelName: channelName,
      channelDescription: channelDescription,
    );
    if (!state.isSyncPending) {
      emit(state.copyWith(isSyncPending: true));
    }

    _debounceTimer = Timer(_syncDebounceDuration, () async {
      if (isClosed) return;
      final params = _pendingDebounceParams;
      _pendingDebounceParams = null;
      if (params == null) return;
      await save(
        showTranslation: params.showTranslation,
        channelName: params.channelName,
        channelDescription: params.channelDescription,
        notifyUser: false,
      );
    });
  }

  /// Flushes any pending debounced sync or in-flight save before leaving the
  /// reminder screen.
  Future<void> flushPendingSave() async {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer?.cancel();
      final params = _pendingDebounceParams;
      _pendingDebounceParams = null;
      if (params != null && !isClosed) {
        await save(
          showTranslation: params.showTranslation,
          channelName: params.channelName,
          channelDescription: params.channelDescription,
          notifyUser: false,
        );
        return;
      }
    }
    if (_activeSaveCompleter != null) {
      await _activeSaveCompleter!.future;
    }
  }

  /// Disables persisted/scheduled reminders immediately when the user turns
  /// the switch off, including cancelling any pending or in-flight enable.
  Future<void> disableIfCurrentlyScheduled({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
  }) async {
    _debounceTimer?.cancel();
    _pendingDebounceParams = null;
    if (!_isSaving && !_getSettings().isEnabled) {
      if (state.isSyncPending) {
        emit(state.copyWith(isSyncPending: false));
      }
      return;
    }
    await save(
      showTranslation: showTranslation,
      channelName: channelName,
      channelDescription: channelDescription,
      notifyUser: true,
    );
  }

  Future<void> save({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    bool notifyUser = true,
  }) async {
    _debounceTimer?.cancel();
    _pendingDebounceParams = null;
    _pendingSaveParams = (
      showTranslation: showTranslation,
      channelName: channelName,
      channelDescription: channelDescription,
      notifyUser: notifyUser,
    );
    if (_isSaving) {
      await _activeSaveCompleter?.future;
      return;
    }

    _isSaving = true;
    _activeSaveCompleter = Completer<void>();
    try {
      while (_pendingSaveParams != null && !isClosed) {
        final params = _pendingSaveParams!;
        _pendingSaveParams = null;
        await _executeSave(
          showTranslation: params.showTranslation,
          channelName: params.channelName,
          channelDescription: params.channelDescription,
          notifyUser: params.notifyUser,
        );
      }
    } finally {
      _isSaving = false;
      if (!(_activeSaveCompleter?.isCompleted ?? true)) {
        _activeSaveCompleter?.complete();
      }
      _activeSaveCompleter = null;
    }
  }

  Future<void> _executeSave({
    required bool showTranslation,
    required String channelName,
    required String channelDescription,
    required bool notifyUser,
  }) async {
    final settings = state.toSettings();

    if (settings.isEnabled) {
      if (!settings.hasValidWeekdays) {
        emit(
          state.copyWith(
            isSyncPending: false,
            feedback: ReminderFeedback.weekdaysRequired,
            notifyFeedback: true,
            feedbackId: state.feedbackId + 1,
          ),
        );
        return;
      }

      if (!settings.hasValidTimes) {
        emit(
          state.copyWith(
            isSyncPending: false,
            feedback: ReminderFeedback.duplicateTimes,
            notifyFeedback: true,
            feedbackId: state.feedbackId + 1,
          ),
        );
        return;
      }
    }

    emit(
      state.copyWith(status: ReminderStatus.saving, isSyncPending: false),
    );

    try {
      final outcome = await _saveAndSchedule(
        settings,
        showTranslation: showTranslation,
        channelName: channelName,
        channelDescription: channelDescription,
      );
      if (isClosed) return;
      // Skip intermediate emissions if a newer change was queued while saving.
      if (_pendingSaveParams != null) return;

      final feedback = switch (outcome) {
        ReminderScheduleOutcome.scheduled => ReminderFeedback.saved,
        ReminderScheduleOutcome.disabled => ReminderFeedback.disabled,
        ReminderScheduleOutcome.permissionDenied =>
          ReminderFeedback.permissionDenied,
        ReminderScheduleOutcome.noMatchingItems =>
          ReminderFeedback.noMatchingItems,
      };

      final shouldNotify =
          notifyUser ||
          outcome == ReminderScheduleOutcome.permissionDenied ||
          outcome == ReminderScheduleOutcome.noMatchingItems;

      final nextIsEnabled = outcome == ReminderScheduleOutcome.permissionDenied
          ? _getSettings().isEnabled
          : state.isEnabled;

      emit(
        state.copyWith(
          status: ReminderStatus.ready,
          isEnabled: nextIsEnabled,
          isSyncPending: false,
          feedback: feedback,
          notifyFeedback: shouldNotify,
          feedbackId: state.feedbackId + 1,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      if (_pendingSaveParams != null) return;
      emit(
        state.copyWith(
          status: ReminderStatus.ready,
          isEnabled: _getSettings().isEnabled,
          isSyncPending: false,
          feedback: ReminderFeedback.saveError,
          notifyFeedback: true,
          feedbackId: state.feedbackId + 1,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _debounceTimer?.cancel();
    await _categoriesSub?.cancel();
    return super.close();
  }
}
