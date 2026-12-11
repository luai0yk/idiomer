import 'package:flutter/foundation.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';

abstract class LicensesLocalDataSource {
  Future<List<PackageLicenseData>> loadLicenses({bool forceRefresh = false});
}

class LicensesLocalDataSourceImpl implements LicensesLocalDataSource {
  final Stream<LicenseEntry> Function()? _licenseStreamBuilder;
  List<PackageLicenseData>? _cachedLicenses;

  LicensesLocalDataSourceImpl({
    Stream<LicenseEntry> Function()? licenseStreamBuilder,
  }) : _licenseStreamBuilder = licenseStreamBuilder;

  @override
  Future<List<PackageLicenseData>> loadLicenses({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedLicenses != null) {
      return _cachedLicenses!;
    }

    final Map<String, List<LicenseEntry>> packageMap = {};
    final stream = _licenseStreamBuilder?.call() ?? LicenseRegistry.licenses;

    await for (final LicenseEntry entry in stream) {
      for (final String package in entry.packages) {
        packageMap.putIfAbsent(package, () => []).add(entry);
      }
    }

    final sortedKeys = packageMap.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    _cachedLicenses = sortedKeys
        .map(
          (pkg) => PackageLicenseData(
            packageName: pkg,
            licenses: List.unmodifiable(packageMap[pkg]!),
          ),
        )
        .toList(growable: false);

    return _cachedLicenses!;
  }

  @visibleForTesting
  void clearCache() {
    _cachedLicenses = null;
  }
}
