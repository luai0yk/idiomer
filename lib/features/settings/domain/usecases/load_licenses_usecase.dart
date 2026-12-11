import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/features/settings/domain/repositories/licenses_repository.dart';

class LoadLicensesUseCase {
  final LicensesRepository _repository;

  const LoadLicensesUseCase(this._repository);

  Future<List<PackageLicenseData>> call({bool forceRefresh = false}) {
    return _repository.loadLicenses(forceRefresh: forceRefresh);
  }
}
