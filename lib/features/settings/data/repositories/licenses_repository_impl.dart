import 'package:idiomer/features/settings/data/datasources/licenses_local_data_source.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/features/settings/domain/repositories/licenses_repository.dart';

class LicensesRepositoryImpl implements LicensesRepository {
  final LicensesLocalDataSource _localDataSource;

  const LicensesRepositoryImpl({
    required LicensesLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  @override
  Future<List<PackageLicenseData>> loadLicenses({bool forceRefresh = false}) {
    return _localDataSource.loadLicenses(forceRefresh: forceRefresh);
  }
}
