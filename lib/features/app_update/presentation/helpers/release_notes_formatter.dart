/// Filters bilingual (English/Arabic) release notes to match the active locale.
class ReleaseNotesFormatter {
  ReleaseNotesFormatter._();

  static final RegExp _arabicScript = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]',
  );
  static final RegExp _latinLetters = RegExp(r'[A-Za-z]');
  static final RegExp _dividerLine = RegExp(r'^[-*_]{3,}$');
  static final RegExp _headerDecoration = RegExp(r'[#*_`\[\]:\-()]');

  static String formatForLocale(
    String rawNotes, {
    required bool isArabic,
  }) {
    final trimmed = rawNotes.trim();
    if (trimmed.isEmpty) return '';

    final lines = trimmed.split(RegExp(r'\r?\n'));
    final sectioned = _extractLanguageSection(lines, isArabic: isArabic);
    if (sectioned != null) return sectioned;

    final filtered = <String>[];
    for (final line in lines) {
      final clean = line.trim();
      if (clean.isEmpty) {
        if (filtered.isNotEmpty && filtered.last.isNotEmpty) {
          filtered.add('');
        }
        continue;
      }
      if (_dividerLine.hasMatch(clean)) continue;

      final hasArabic = _arabicScript.hasMatch(clean);
      final hasLatin = _latinLetters.hasMatch(clean);

      if (isArabic) {
        if (hasArabic) filtered.add(line.trimRight());
      } else {
        if (!hasArabic && hasLatin) filtered.add(line.trimRight());
      }
    }

    while (filtered.isNotEmpty && filtered.last.isEmpty) {
      filtered.removeLast();
    }

    // Fall back to the full notes if no lines matched the requested language.
    if (filtered.isEmpty) return trimmed;
    return filtered.join('\n');
  }

  static String? _extractLanguageSection(
    List<String> lines, {
    required bool isArabic,
  }) {
    final sections = <String, List<String>>{};
    String? currentLang;
    var foundExplicitHeader = false;

    for (final line in lines) {
      final headerLang = _parseHeaderLanguage(line);
      if (headerLang != null) {
        foundExplicitHeader = true;
        currentLang = headerLang;
        sections.putIfAbsent(currentLang, () => <String>[]);
        continue;
      }
      if (currentLang != null) {
        final clean = line.trim();
        if (_dividerLine.hasMatch(clean)) continue;
        sections[currentLang]!.add(line.trimRight());
      }
    }

    if (!foundExplicitHeader) return null;

    final targetKey = isArabic ? 'ar' : 'en';
    final targetLines = sections[targetKey];
    if (targetLines == null) return null;

    final cleaned = _trimBlankLines(targetLines);
    return cleaned.isEmpty ? null : cleaned.join('\n');
  }

  static String? _parseHeaderLanguage(String line) {
    final stripped = line.replaceAll(_headerDecoration, ' ').trim().toLowerCase();
    if (stripped.isEmpty) return null;
    if (stripped == 'en' || stripped == 'eng' || stripped == 'english') {
      return 'en';
    }
    if (stripped == 'ar' ||
        stripped == 'arabic' ||
        stripped == 'العربية' ||
        stripped == 'عربي' ||
        stripped == 'بالعربية') {
      return 'ar';
    }
    return null;
  }

  static List<String> _trimBlankLines(List<String> lines) {
    var start = 0;
    while (start < lines.length && lines[start].trim().isEmpty) {
      start++;
    }
    var end = lines.length;
    while (end > start && lines[end - 1].trim().isEmpty) {
      end--;
    }
    return lines.sublist(start, end);
  }
}
