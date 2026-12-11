import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Represents a third-party package and its associated open-source license entries.
class PackageLicenseData extends Equatable {
  final String packageName;
  final List<LicenseEntry> licenses;

  const PackageLicenseData({
    required this.packageName,
    required this.licenses,
  });

  @override
  List<Object?> get props => [packageName, licenses];
}
