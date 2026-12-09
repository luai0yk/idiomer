import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';

String contentTypeLabel(AppLocalizations l10n, ContentType type) {
  return switch (type) {
    ContentType.idiom => l10n.idioms,
    ContentType.expression => l10n.expressions,
    ContentType.slang => l10n.slang,
    ContentType.proverb => l10n.proverbs,
  };
}

String contentTypePluralLabel(AppLocalizations l10n, ContentType type) {
  return switch (type) {
    ContentType.idiom => l10n.idioms,
    ContentType.expression => l10n.expressions,
    ContentType.slang => l10n.slang,
    ContentType.proverb => l10n.proverbs,
  };
}

String contentRegionLabel(AppLocalizations l10n, ContentRegion region) {
  return switch (region) {
    ContentRegion.us => l10n.us,
    ContentRegion.uk => l10n.uk,
    ContentRegion.both => l10n.usUk,
  };
}

String contentTypeRegionLabel(
  AppLocalizations l10n,
  ContentType type,
  ContentRegion region,
) {
  return '${contentTypeLabel(l10n, type)} / ${contentRegionLabel(l10n, region)}';
}

/// Joins any active filter values (`type`, `region`, `categoryName`) into a
/// single concise display label, or returns `null` when no filter is active.
String? contentFilterSummaryLabel(
  AppLocalizations l10n, {
  ContentType? type,
  ContentRegion? region,
  String? categoryName,
}) {
  final parts = <String>[
    if (type != null) contentTypeLabel(l10n, type),
    if (region != null) contentRegionLabel(l10n, region),
    if (categoryName != null && categoryName.trim().isNotEmpty)
      categoryName.trim(),
  ];
  if (parts.isEmpty) return null;
  return parts.join(' • ');
}
