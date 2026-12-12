import 'package:flutter_test/flutter_test.dart';
import 'package:idiomer/features/app_update/presentation/helpers/release_notes_formatter.dart';

void main() {
  group('ReleaseNotesFormatter', () {
    test('extracts matching section when explicit English and Arabic headers exist', () {
      const notes = '''
## English
- Improved Idiomer speed
- Fixed minor bugs

## العربية
- تحسين سرعة Idiomer
- إصلاح بعض الأخطاء
''';

      expect(
        ReleaseNotesFormatter.formatForLocale(notes, isArabic: false),
        '- Improved Idiomer speed\n- Fixed minor bugs',
      );
      expect(
        ReleaseNotesFormatter.formatForLocale(notes, isArabic: true),
        '- تحسين سرعة Idiomer\n- إصلاح بعض الأخطاء',
      );
    });

    test('filters mixed lines without headers by script while preserving brand names in Arabic', () {
      const notes = '''
- Added offline update checker
- Faster GitHub release checks

---

- إضافة التحقق من تحديثات GitHub
- تحسين الأداء العام
''';

      expect(
        ReleaseNotesFormatter.formatForLocale(notes, isArabic: false),
        '- Added offline update checker\n- Faster GitHub release checks',
      );
      expect(
        ReleaseNotesFormatter.formatForLocale(notes, isArabic: true),
        '- إضافة التحقق من تحديثات GitHub\n- تحسين الأداء العام',
      );
    });

    test('falls back to original notes when target language has no matching text', () {
      const englishOnly = '- Bug fixes and stability improvements';
      expect(
        ReleaseNotesFormatter.formatForLocale(englishOnly, isArabic: true),
        englishOnly,
      );

      const arabicOnly = '- إصلاح الأخطاء وتحسين الاستقرار';
      expect(
        ReleaseNotesFormatter.formatForLocale(arabicOnly, isArabic: false),
        arabicOnly,
      );
    });
  });
}
