import 'package:equatable/equatable.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';

enum LicensesStatus { initial, loading, loaded, error }

const Object _sentinel = Object();

class LicensesState extends Equatable {
  final LicensesStatus status;
  final List<PackageLicenseData> allPackages;
  final List<PackageLicenseData> filteredPackages;
  final String searchQuery;
  final String? errorMessage;

  const LicensesState({
    this.status = LicensesStatus.initial,
    this.allPackages = const [],
    this.filteredPackages = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  LicensesState copyWith({
    LicensesStatus? status,
    List<PackageLicenseData>? allPackages,
    List<PackageLicenseData>? filteredPackages,
    String? searchQuery,
    Object? errorMessage = _sentinel,
  }) {
    return LicensesState(
      status: status ?? this.status,
      allPackages: allPackages ?? this.allPackages,
      filteredPackages: filteredPackages ?? this.filteredPackages,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allPackages,
    filteredPackages,
    searchQuery,
    errorMessage,
  ];
}
