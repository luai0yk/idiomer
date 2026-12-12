import 'package:idiomer/features/app_update/domain/entities/app_release_info.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_result.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';

/// Parses GitHub Releases REST API JSON payloads into [AppReleaseInfo].
class GithubReleaseParser {
  const GithubReleaseParser();

  AppUpdateResult<AppReleaseInfo> parseLatestRelease(dynamic payload) {
    if (payload is! Map) {
      return const AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.invalidResponse,
          message: 'Release payload is not a JSON object.',
        ),
      );
    }

    final json = payload.map((key, value) => MapEntry(key.toString(), value));

    if (json['draft'] == true || json['prerelease'] == true) {
      return const AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.noReleaseFound,
          message: 'No stable published release available.',
        ),
      );
    }

    final rawTag = json['tag_name'];
    if (rawTag is! String || rawTag.trim().isEmpty) {
      return const AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.invalidReleaseTag,
          message: 'Missing release tag_name.',
        ),
      );
    }

    final parsedVersion = SemanticVersion.tryParse(rawTag);
    if (parsedVersion == null) {
      return AppUpdateError(
        AppUpdateFailure(
          type: AppUpdateFailureType.invalidReleaseTag,
          message: 'Invalid semantic release tag: $rawTag',
        ),
      );
    }

    final rawBody = json['body'];
    final releaseNotes = rawBody is String ? rawBody.trim() : '';

    final rawName = json['name'];
    final name = rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : null;

    final rawHtmlUrl = json['html_url'];
    final htmlUrl = rawHtmlUrl is String && rawHtmlUrl.trim().isNotEmpty
        ? rawHtmlUrl.trim()
        : null;

    final rawPublishedAt = json['published_at'];
    final publishedAt = rawPublishedAt is String
        ? DateTime.tryParse(rawPublishedAt)
        : null;

    return AppUpdateSuccess(
      AppReleaseInfo(
        tagName: rawTag.trim(),
        version: parsedVersion,
        name: name,
        releaseNotes: releaseNotes,
        htmlUrl: htmlUrl,
        publishedAt: publishedAt,
      ),
    );
  }
}
