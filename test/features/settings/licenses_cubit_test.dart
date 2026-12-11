import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/features/settings/data/datasources/licenses_local_data_source.dart';
import 'package:idiomer/features/settings/data/repositories/licenses_repository_impl.dart';
import 'package:idiomer/features/settings/domain/entities/package_license_data.dart';
import 'package:idiomer/features/settings/domain/repositories/licenses_repository.dart';
import 'package:idiomer/features/settings/domain/usecases/load_licenses_usecase.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_cubit.dart';
import 'package:idiomer/features/settings/presentation/cubit/licenses_state.dart';
import 'package:mocktail/mocktail.dart';

class _FakeLicenseEntry extends LicenseEntry {
  @override
  final Iterable<String> packages;

  @override
  final Iterable<LicenseParagraph> paragraphs;

  _FakeLicenseEntry({required this.packages, required this.paragraphs});
}

class _MockLoadLicensesUseCase extends Mock implements LoadLicensesUseCase {}

void main() {
  group('LicensesLocalDataSourceImpl', () {
    test(
      'groups entries by package, sorts alphabetically, and caches',
      () async {
        var streamBuildCount = 0;
        final dataSource = LicensesLocalDataSourceImpl(
          licenseStreamBuilder: () {
            streamBuildCount++;
            return Stream.fromIterable([
              _FakeLicenseEntry(
                packages: ['zlib', 'alpha'],
                paragraphs: const [LicenseParagraph('MIT License', 0)],
              ),
              _FakeLicenseEntry(
                packages: ['Alpha'],
                paragraphs: const [LicenseParagraph('Apache 2.0', 0)],
              ),
            ]);
          },
        );

        final first = await dataSource.loadLicenses();
        expect(first.map((e) => e.packageName).toList(), [
          'alpha',
          'Alpha',
          'zlib',
        ]);
        expect(first.first.licenses.length, 1);
        expect(streamBuildCount, 1);

        final cached = await dataSource.loadLicenses();
        expect(cached, same(first));
        expect(streamBuildCount, 1);

        final refreshed = await dataSource.loadLicenses(forceRefresh: true);
        expect(refreshed.length, 3);
        expect(streamBuildCount, 2);
      },
    );

    test('repository delegates to local data source', () async {
      final dataSource = LicensesLocalDataSourceImpl(
        licenseStreamBuilder: () => Stream.value(
          _FakeLicenseEntry(
            packages: const ['flutter_bloc'],
            paragraphs: const [LicenseParagraph('MIT', 0)],
          ),
        ),
      );
      final LicensesRepository repository = LicensesRepositoryImpl(
        localDataSource: dataSource,
      );

      final result = await repository.loadLicenses();
      expect(result.length, 1);
      expect(result.first.packageName, 'flutter_bloc');
    });
  });

  group('LicensesCubit', () {
    late _MockLoadLicensesUseCase mockLoadLicenses;
    late List<PackageLicenseData> samplePackages;

    setUp(() {
      mockLoadLicenses = _MockLoadLicensesUseCase();
      samplePackages = [
        PackageLicenseData(
          packageName: 'equatable',
          licenses: [
            _FakeLicenseEntry(
              packages: const ['equatable'],
              paragraphs: const [LicenseParagraph('MIT License', 0)],
            ),
          ],
        ),
        PackageLicenseData(
          packageName: 'flutter_bloc',
          licenses: [
            _FakeLicenseEntry(
              packages: const ['flutter_bloc'],
              paragraphs: const [LicenseParagraph('MIT License', 0)],
            ),
          ],
        ),
        PackageLicenseData(
          packageName: 'go_router',
          licenses: [
            _FakeLicenseEntry(
              packages: const ['go_router'],
              paragraphs: const [LicenseParagraph('BSD-3-Clause', 0)],
            ),
          ],
        ),
      ];
    });

    test('loads packages and filters case-insensitively on search', () async {
      when(
        () => mockLoadLicenses(forceRefresh: any(named: 'forceRefresh')),
      ).thenAnswer((_) async => samplePackages);

      final cubit = LicensesCubit(loadLicenses: mockLoadLicenses);
      addTearDown(cubit.close);

      await cubit.loadLicenses();
      expect(cubit.state.status, LicensesStatus.loaded);
      expect(cubit.state.allPackages.length, 3);
      expect(cubit.state.filteredPackages.length, 3);

      cubit.onSearchChanged('BLOC');
      expect(cubit.state.searchQuery, 'BLOC');
      expect(cubit.state.filteredPackages.map((e) => e.packageName).toList(), [
        'flutter_bloc',
      ]);

      cubit.clearSearch();
      expect(cubit.state.searchQuery, '');
      expect(cubit.state.filteredPackages.length, 3);
    });

    test('emits error state on failure and recovers on retry', () async {
      when(
        () => mockLoadLicenses(forceRefresh: false),
      ).thenThrow(Exception('boom'));
      when(
        () => mockLoadLicenses(forceRefresh: true),
      ).thenAnswer((_) async => samplePackages);

      final cubit = LicensesCubit(loadLicenses: mockLoadLicenses);
      addTearDown(cubit.close);

      await cubit.loadLicenses();
      expect(cubit.state.status, LicensesStatus.error);
      expect(cubit.state.errorMessage, contains('boom'));

      await cubit.retry();
      expect(cubit.state.status, LicensesStatus.loaded);
      expect(cubit.state.allPackages.length, 3);
      expect(cubit.state.errorMessage, isNull);
    });
  });
}
