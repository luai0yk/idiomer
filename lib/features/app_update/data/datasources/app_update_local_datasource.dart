import 'package:idiomer/core/services/cash/cash_keys.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';

abstract interface class AppUpdateLocalDataSource {
  bool isAutoUpdateDialogSuppressed();
  Future<void> setAutoUpdateDialogSuppressed(bool suppressed);
}

class AppUpdateLocalDataSourceImpl implements AppUpdateLocalDataSource {
  final CashService _cashService;

  const AppUpdateLocalDataSourceImpl({required CashService cashService})
    : _cashService = cashService;

  @override
  bool isAutoUpdateDialogSuppressed() {
    return _cashService.getBool(
      CashKeys.suppressAutoUpdateDialog,
      defaultValue: false,
    );
  }

  @override
  Future<void> setAutoUpdateDialogSuppressed(bool suppressed) async {
    await _cashService.setBool(CashKeys.suppressAutoUpdateDialog, suppressed);
  }
}
