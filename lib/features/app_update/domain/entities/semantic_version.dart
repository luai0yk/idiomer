import 'package:equatable/equatable.dart';

/// Semantic version representation supporting comparison according to SemVer 2.0.0.
class SemanticVersion extends Equatable implements Comparable<SemanticVersion> {
  final int major;
  final int minor;
  final int patch;
  final String? preRelease;

  const SemanticVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.preRelease,
  });

  static final RegExp _digitsOnly = RegExp(r'^\d+$');
  static final RegExp _preReleaseSegment = RegExp(r'^[0-9A-Za-z-]+$');

  /// Attempts to parse [raw] (e.g., `v1.2.3`, `1.2.3+4`, `1.2.3-beta.1`, `1.2`).
  ///
  /// Returns `null` if [raw] is not a valid semantic version string.
  static SemanticVersion? tryParse(String raw) {
    var normalized = raw.trim();
    if (normalized.isEmpty) return null;

    if ((normalized.startsWith('v') || normalized.startsWith('V')) &&
        normalized.length > 1) {
      final afterPrefix = normalized.substring(1);
      if (!afterPrefix.startsWith(RegExp(r'\d'))) return null;
      normalized = afterPrefix;
    }

    // Strip build metadata (+...) since it does not affect version precedence.
    final plusIndex = normalized.indexOf('+');
    if (plusIndex != -1) {
      final buildMeta = normalized.substring(plusIndex + 1);
      if (buildMeta.isEmpty) return null;
      normalized = normalized.substring(0, plusIndex);
    }

    String? preRelease;
    final dashIndex = normalized.indexOf('-');
    if (dashIndex != -1) {
      preRelease = normalized.substring(dashIndex + 1);
      if (preRelease.isEmpty) return null;
      final segments = preRelease.split('.');
      if (segments.any((s) => s.isEmpty || !_preReleaseSegment.hasMatch(s))) {
        return null;
      }
      normalized = normalized.substring(0, dashIndex);
    }

    final coreParts = normalized.split('.');
    if (coreParts.length < 2 || coreParts.length > 3) return null;

    for (final part in coreParts) {
      if (!_digitsOnly.hasMatch(part)) return null;
    }

    final major = int.tryParse(coreParts[0]);
    final minor = int.tryParse(coreParts[1]);
    final patch = coreParts.length == 3 ? int.tryParse(coreParts[2]) : 0;

    if (major == null || minor == null || patch == null) return null;

    return SemanticVersion(
      major: major,
      minor: minor,
      patch: patch,
      preRelease: preRelease,
    );
  }

  /// Parses [raw] or throws a [FormatException] if invalid.
  factory SemanticVersion.parse(String raw) {
    final parsed = tryParse(raw);
    if (parsed == null) {
      throw FormatException('Invalid semantic version: "$raw"');
    }
    return parsed;
  }

  String get formatted =>
      preRelease == null ? '$major.$minor.$patch' : '$major.$minor.$patch-$preRelease';

  bool operator >(SemanticVersion other) => compareTo(other) > 0;
  bool operator <(SemanticVersion other) => compareTo(other) < 0;
  bool operator >=(SemanticVersion other) => compareTo(other) >= 0;
  bool operator <=(SemanticVersion other) => compareTo(other) <= 0;

  @override
  int compareTo(SemanticVersion other) {
    final majorCmp = major.compareTo(other.major);
    if (majorCmp != 0) return majorCmp;

    final minorCmp = minor.compareTo(other.minor);
    if (minorCmp != 0) return minorCmp;

    final patchCmp = patch.compareTo(other.patch);
    if (patchCmp != 0) return patchCmp;

    if (preRelease == null && other.preRelease == null) return 0;
    // A normal version has higher precedence than a pre-release version.
    if (preRelease == null) return 1;
    if (other.preRelease == null) return -1;

    return _comparePreRelease(preRelease!, other.preRelease!);
  }

  static int _comparePreRelease(String a, String b) {
    final partsA = a.split('.');
    final partsB = b.split('.');
    final minLength = partsA.length < partsB.length
        ? partsA.length
        : partsB.length;

    for (var i = 0; i < minLength; i++) {
      final segA = partsA[i];
      final segB = partsB[i];
      final numA = _digitsOnly.hasMatch(segA) ? int.tryParse(segA) : null;
      final numB = _digitsOnly.hasMatch(segB) ? int.tryParse(segB) : null;

      if (numA != null && numB != null) {
        final cmp = numA.compareTo(numB);
        if (cmp != 0) return cmp;
      } else if (numA != null) {
        // Numeric identifiers always have lower precedence than non-numeric.
        return -1;
      } else if (numB != null) {
        return 1;
      } else {
        final cmp = segA.compareTo(segB);
        if (cmp != 0) return cmp;
      }
    }

    return partsA.length.compareTo(partsB.length);
  }

  @override
  List<Object?> get props => [major, minor, patch, preRelease];

  @override
  String toString() => formatted;
}
