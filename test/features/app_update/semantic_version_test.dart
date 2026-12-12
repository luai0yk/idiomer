import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/features/app_update/domain/entities/semantic_version.dart';

void main() {
  group('SemanticVersion', () {
    test('parses standard, v-prefixed, short, pre-release, and build tags', () {
      expect(
        SemanticVersion.tryParse('1.0.7'),
        const SemanticVersion(major: 1, minor: 0, patch: 7),
      );
      expect(
        SemanticVersion.tryParse('v1.2.3'),
        const SemanticVersion(major: 1, minor: 2, patch: 3),
      );
      expect(
        SemanticVersion.tryParse('V2.0.0+15'),
        const SemanticVersion(major: 2, minor: 0, patch: 0),
      );
      expect(
        SemanticVersion.tryParse('v1.4'),
        const SemanticVersion(major: 1, minor: 4, patch: 0),
      );
      expect(
        SemanticVersion.tryParse('1.2.3-beta.1+42'),
        const SemanticVersion(
          major: 1,
          minor: 2,
          patch: 3,
          preRelease: 'beta.1',
        ),
      );
    });

    test('returns null for invalid version strings', () {
      for (final invalid in [
        '',
        '   ',
        'v',
        'latest',
        'release-1.0.0',
        '1',
        '1.2.3.4',
        '1.2.3+',
        '1.2.3-',
        '1.2.3-alpha..1',
        'v1.x.0',
      ]) {
        expect(SemanticVersion.tryParse(invalid), isNull, reason: invalid);
      }
    });

    test('compares major, minor, patch, and pre-release precedence', () {
      expect(
        SemanticVersion.parse('1.0.8') > SemanticVersion.parse('1.0.7'),
        isTrue,
      );
      expect(
        SemanticVersion.parse('1.1.0') > SemanticVersion.parse('1.0.99'),
        isTrue,
      );
      expect(
        SemanticVersion.parse('2.0.0') > SemanticVersion.parse('1.9.9'),
        isTrue,
      );
      expect(
        SemanticVersion.parse('1.0.0') > SemanticVersion.parse('1.0.0-beta.2'),
        isTrue,
      );
      expect(
        SemanticVersion.parse('1.0.0-beta.10') >
            SemanticVersion.parse('1.0.0-beta.2'),
        isTrue,
      );
      expect(
        SemanticVersion.parse('1.0.0-alpha') >
            SemanticVersion.parse('1.0.0-1'),
        isTrue,
      );
      expect(
        SemanticVersion.parse('1.0.7+1').compareTo(
          SemanticVersion.parse('1.0.7+2'),
        ),
        0,
      );
    });
  });
}
