import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/core/services/cash/cash_service.dart';
import 'package:idiomer/features/app_update/data/datasources/app_update_local_datasource.dart';
import 'package:idiomer/features/app_update/data/datasources/app_version_datasource.dart';
import 'package:idiomer/features/app_update/data/datasources/github_releases_remote_datasource.dart';
import 'package:idiomer/features/app_update/data/models/github_release_parser.dart';
import 'package:idiomer/features/app_update/data/repositories/app_update_repository_impl.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('GithubReleaseParser', () {
    const parser = GithubReleaseParser();

    test('parses valid release payload and trims release notes', () {
      final result = parser.parseLatestRelease({
        'tag_name': 'v1.2.0',
        'name': 'Idiomer 1.2.0',
        'body': '  - Added new idioms\n  - Bug fixes  ',
        'html_url': 'https://github.com/luai0yk/idiomer/releases/tag/v1.2.0',
        'published_at': '2026-12-01T10:00:00Z',
        'draft': false,
        'prerelease': false,
      });

      result.when(
        success: (release) {
          expect(release.tagName, 'v1.2.0');
          expect(release.version, const SemanticVersion(major: 1, minor: 2, patch: 0));
          expect(release.name, 'Idiomer 1.2.0');
          expect(release.releaseNotes, '- Added new idioms\n  - Bug fixes');
          expect(release.hasReleaseNotes, isTrue);
        },
        failure: (failure) => fail('Unexpected failure: $failure'),
      );
    });

    test('handles missing release notes gracefully', () {
      final result = parser.parseLatestRelease({
        'tag_name': '1.2.0',
        'body': null,
      });

      result.when(
        success: (release) {
          expect(release.releaseNotes, '');
          expect(release.hasReleaseNotes, isFalse);
        },
        failure: (failure) => fail('Unexpected failure: $failure'),
      );
    });

    test('returns invalidReleaseTag when tag_name is invalid or missing', () {
      final invalidTag = parser.parseLatestRelease({'tag_name': 'nightly'});
      invalidTag.when(
        success: (_) => fail('Expected failure'),
        failure: (failure) =>
            expect(failure.type, AppUpdateFailureType.invalidReleaseTag),
      );

      final missingTag = parser.parseLatestRelease({'name': 'No tag'});
      missingTag.when(
        success: (_) => fail('Expected failure'),
        failure: (failure) =>
            expect(failure.type, AppUpdateFailureType.invalidReleaseTag),
      );
    });

    test('returns noReleaseFound for draft or prerelease payloads', () {
      final draft = parser.parseLatestRelease({
        'tag_name': 'v1.2.0',
        'draft': true,
      });
      draft.when(
        success: (_) => fail('Expected failure'),
        failure: (failure) =>
            expect(failure.type, AppUpdateFailureType.noReleaseFound),
      );
    });
  });

  group('GithubReleasesRemoteDataSourceImpl', () {
    late HttpServer server;

    tearDown(() async {
      await server.close(force: true);
    });

    test('fetches and parses latest release from GitHub API response', () async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        expect(request.headers.value('accept'), 'application/vnd.github+json');
        expect(request.headers.value('user-agent'), 'Idiomer-App');
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'tag_name': 'v2.0.0',
              'body': 'Major update',
              'draft': false,
              'prerelease': false,
            }),
          );
        await request.response.close();
      });

      final dataSource = GithubReleasesRemoteDataSourceImpl(
        latestReleaseUri: Uri.parse('http://127.0.0.1:${server.port}/latest'),
      );

      final result = await dataSource.fetchLatestRelease();
      result.when(
        success: (release) {
          expect(release.version, const SemanticVersion(major: 2, minor: 0, patch: 0));
          expect(release.releaseNotes, 'Major update');
        },
        failure: (failure) => fail('Unexpected failure: $failure'),
      );
    });

    test('maps 404, 500, and malformed JSON to typed failures', () async {
      var statusCode = HttpStatus.notFound;
      var body = '{"message":"Not Found"}';

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response
          ..statusCode = statusCode
          ..write(body);
        await request.response.close();
      });

      final dataSource = GithubReleasesRemoteDataSourceImpl(
        latestReleaseUri: Uri.parse('http://127.0.0.1:${server.port}/latest'),
      );

      final notFound = await dataSource.fetchLatestRelease();
      notFound.when(
        success: (_) => fail('Expected 404 failure'),
        failure: (f) => expect(f.type, AppUpdateFailureType.noReleaseFound),
      );

      statusCode = HttpStatus.internalServerError;
      final serverError = await dataSource.fetchLatestRelease();
      serverError.when(
        success: (_) => fail('Expected 500 failure'),
        failure: (f) => expect(f.type, AppUpdateFailureType.unavailable),
      );

      statusCode = HttpStatus.ok;
      body = 'not-json';
      final malformed = await dataSource.fetchLatestRelease();
      malformed.when(
        success: (_) => fail('Expected invalidResponse failure'),
        failure: (f) => expect(f.type, AppUpdateFailureType.invalidResponse),
      );
    });

    test('maps unreachable host to network failure', () async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final closedPort = server.port;
      await server.close(force: true);

      final dataSource = GithubReleasesRemoteDataSourceImpl(
        latestReleaseUri: Uri.parse('http://127.0.0.1:$closedPort/latest'),
      );

      final result = await dataSource.fetchLatestRelease();
      result.when(
        success: (_) => fail('Expected network failure'),
        failure: (f) => expect(f.type, AppUpdateFailureType.network),
      );
    });
  });

  group('AppUpdateRepositoryImpl & local preference persistence', () {
    late HttpServer server;

    tearDown(() async {
      await server.close(force: true);
    });

    test('compares installed version with latest release and persists opt-out', () async {
      SharedPreferences.setMockInitialValues({});
      await CashService.instance.init();

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response
          ..statusCode = HttpStatus.ok
          ..write(jsonEncode({'tag_name': 'v1.1.0', 'body': 'Notes'}));
        await request.response.close();
      });

      final repository = AppUpdateRepositoryImpl(
        versionDataSource: AppVersionDataSourceImpl(
          versionLoader: () async => '1.0.7',
        ),
        remoteDataSource: GithubReleasesRemoteDataSourceImpl(
          latestReleaseUri: Uri.parse('http://127.0.0.1:${server.port}/latest'),
        ),
        localDataSource: AppUpdateLocalDataSourceImpl(
          cashService: CashService.instance,
        ),
      );

      expect(repository.isAutoUpdateDialogSuppressed(), isFalse);
      await repository.setAutoUpdateDialogSuppressed(true);
      expect(repository.isAutoUpdateDialogSuppressed(), isTrue);

      final result = await repository.checkForUpdate();
      result.when(
        success: (check) {
          expect(check.isUpdateAvailable, isTrue);
          expect(check.currentVersion.formatted, '1.0.7');
          expect(check.latestRelease.version.formatted, '1.1.0');
        },
        failure: (f) => fail('Unexpected failure: $f'),
      );
    });
  });
}
