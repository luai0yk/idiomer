import 'package:idiomer/features/reminders/domain/entities/reminder_settings.dart';
import 'package:idiomer/features/reminders/domain/repositories/reminders_repository.dart';

class GetReminderSettingsUseCase {
  final RemindersRepository _repository;

  const GetReminderSettingsUseCase(this._repository);

  ReminderSettings call() => _repository.getReminderSettings();
}
