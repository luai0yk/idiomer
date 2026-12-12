import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// Formats a [ContentDetailEntity] into clean shareable text.
class ContentShareFormatter {
  ContentShareFormatter._();

  static String format(
    ContentDetailEntity content, {
    bool includeTranslation = true,
    bool? includeContentTranslation,
    bool? includeDetailsTranslation,
  }) {
    final showContentTranslation =
        includeContentTranslation ?? includeTranslation;
    final showDetailsTranslation =
        includeDetailsTranslation ?? includeTranslation;

    final buffer = StringBuffer()..writeln(content.englishText);
    if (showContentTranslation && content.arabicText.trim().isNotEmpty) {
      buffer.writeln(content.arabicText);
    }

    if (content.definitions.isNotEmpty) {
      buffer.writeln();
      for (final def in content.definitions) {
        final enMeaning = HighlightedMarkupText.stripMarkers(
          def.englishMeaning,
        );
        final arMeaning = HighlightedMarkupText.stripMarkers(def.arabicMeaning);
        buffer.writeln('- $enMeaning');
        if (showDetailsTranslation && arMeaning.trim().isNotEmpty) {
          buffer.writeln('  $arMeaning');
        }
      }
    }

    if (content.examples.isNotEmpty) {
      buffer.writeln();
      for (final ex in content.examples) {
        final enSentence = HighlightedMarkupText.stripMarkers(
          ex.englishSentence,
        );
        final arSentence = HighlightedMarkupText.stripMarkers(
          ex.arabicSentence,
        );
        buffer.writeln('• $enSentence');
        if (showDetailsTranslation && arSentence.trim().isNotEmpty) {
          buffer.writeln('  $arSentence');
        }
      }
    }

    if (content.englishNotes != null &&
        content.englishNotes!.trim().isNotEmpty) {
      buffer.writeln();
      buffer.writeln(content.englishNotes!.trim());
    }

    return buffer.toString().trim();
  }
}
