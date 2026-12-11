import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/features/settings/domain/usecases/load_licenses_usecase.dart';

import 'licenses_state.dart';

class LicensesCubit extends Cubit<LicensesState> {
  final LoadLicensesUseCase _loadLicenses;

  LicensesCubit({required LoadLicensesUseCase loadLicenses})
    : _loadLicenses = loadLicenses,
      super(const LicensesState());

  Future<void> loadLicenses({bool forceRefresh = false}) async {
    emit(state.copyWith(status: LicensesStatus.loading, errorMessage: null));

    try {
      final packages = await _loadLicenses(forceRefresh: forceRefresh);
      if (isClosed) return;

      emit(
        state.copyWith(
          status: LicensesStatus.loaded,
          allPackages: packages,
          filteredPackages: _filterPackages(packages, state.searchQuery),
          errorMessage: null,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: LicensesStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void onSearchChanged(String query) {
    emit(
      state.copyWith(
        searchQuery: query,
        filteredPackages: _filterPackages(state.allPackages, query),
      ),
    );
  }

  void clearSearch() {
    onSearchChanged('');
  }

  Future<void> retry() => loadLicenses(forceRefresh: true);

  List<PackageLicenseData> _filterPackages(
    List<PackageLicenseData> packages,
    String query,
  ) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return packages;
    return packages
        .where((p) => p.packageName.toLowerCase().contains(trimmed))
        .toList(growable: false);
  }
}
