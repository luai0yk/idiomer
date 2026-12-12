import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/features/app_update/data/models/github_release_parser.dart';
import 'package:idiomer/features/app_update/domain/entities/app_release_info.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';

abstract interface class GithubReleasesRemoteDataSource {
  Future<AppUpdateResult<AppReleaseInfo>> fetchLatestRelease();
}

class GithubReleasesRemoteDataSourceImpl
    implements GithubReleasesRemoteDataSource {
  final HttpClient Function() _httpClientFactory;
  final GithubReleaseParser _parser;
  final Uri _latestReleaseUri;
  final Duration _timeout;

  GithubReleasesRemoteDataSourceImpl({
    HttpClient Function()? httpClientFactory,
    GithubReleaseParser parser = const GithubReleaseParser(),
    Uri? latestReleaseUri,
    Duration timeout = const Duration(seconds: 12),
  }) : _httpClientFactory = httpClientFactory ?? HttpClient.new,
       _parser = parser,
       _latestReleaseUri =
           latestReleaseUri ?? Uri.parse(AppConstants.githubLatestReleaseApiUrl),
       _timeout = timeout;

  @override
  Future<AppUpdateResult<AppReleaseInfo>> fetchLatestRelease() async {
    HttpClient? client;
    try {
      client = _httpClientFactory()..connectionTimeout = _timeout;
      final request = await client.getUrl(_latestReleaseUri).timeout(_timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      request.headers.set('X-GitHub-Api-Version', '2022-11-28');
      request.headers.set(HttpHeaders.userAgentHeader, 'Idiomer-App');

      final response = await request.close().timeout(_timeout);
      final body = await utf8.decoder.bind(response).join().timeout(_timeout);

      if (response.statusCode == HttpStatus.notFound) {
        return const AppUpdateError(
          AppUpdateFailure(
            type: AppUpdateFailureType.noReleaseFound,
            message: 'No GitHub release found.',
          ),
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return AppUpdateError(
          AppUpdateFailure(
            type: AppUpdateFailureType.unavailable,
            message: 'GitHub Releases API returned HTTP ${response.statusCode}.',
          ),
        );
      }

      final decoded = jsonDecode(body);
      return _parser.parseLatestRelease(decoded);
    } on SocketException catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.network,
          message: error.message,
        ),
      );
    } on TimeoutException catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.network,
          message: error.message,
        ),
      );
    } on HandshakeException catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.network,
          message: error.message,
        ),
      );
    } on HttpException catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.network,
          message: error.message,
        ),
      );
    } on FormatException catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.invalidResponse,
          message: error.message,
        ),
      );
    } catch (error) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.unavailable,
          message: error.toString(),
        ),
      );
    } finally {
      client?.close(force: true);
    }
  }
}
