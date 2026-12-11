import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';

abstract class LicensesRepository {
  Future<List<PackageLicenseData>> loadLicenses({bool forceRefresh = false});
}
