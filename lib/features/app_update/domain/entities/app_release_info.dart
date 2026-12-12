import 'package:equatable/equatable.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';

/// Domain representation of a published GitHub release.
class AppReleaseInfo extends Equatable {
  final String tagName;
  final SemanticVersion version;
  final String? name;
  final String releaseNotes;
  final String? htmlUrl;
  final DateTime? publishedAt;

  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    this.name,
    required this.releaseNotes,
    this.htmlUrl,
    this.publishedAt,
  });

  bool get hasReleaseNotes => releaseNotes.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    tagName,
    version,
    name,
    releaseNotes,
    htmlUrl,
    publishedAt,
  ];
}
