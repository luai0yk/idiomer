import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';

String idiomTypeLabel(AppLocalizations l10n, IdiomType type) {
  return switch (type) {
    IdiomType.idiom => l10n.idiomTypeIdiom,
    IdiomType.expression => l10n.idiomTypeExpression,
    IdiomType.slang => l10n.idiomTypeSlang,
    IdiomType.proverb => l10n.idiomTypeProverb,
  };
}

String idiomTypePluralLabel(AppLocalizations l10n, IdiomType type) {
  return switch (type) {
    IdiomType.idiom => l10n.idiomTypesIdioms,
    IdiomType.expression => l10n.idiomTypesExpressions,
    IdiomType.slang => l10n.idiomTypesSlang,
    IdiomType.proverb => l10n.idiomTypesProverbs,
  };
}

String idiomRegionLabel(AppLocalizations l10n, IdiomRegion region) {
  return switch (region) {
    IdiomRegion.us => l10n.idiomRegionUs,
    IdiomRegion.uk => l10n.idiomRegionUk,
    IdiomRegion.both => l10n.idiomRegionBoth,
  };
}

String idiomTypeRegionLabel(
  AppLocalizations l10n,
  IdiomType type,
  IdiomRegion region,
) {
  return '${idiomTypeLabel(l10n, type)} / ${idiomRegionLabel(l10n, region)}';
}

/// Joins any active filter values (`type`, `region`, `categoryName`) into a
/// single concise display label, or returns `null` when no filter is active.
String? idiomFilterSummaryLabel(
  AppLocalizations l10n, {
  IdiomType? type,
  IdiomRegion? region,
  String? categoryName,
}) {
  final parts = <String>[
    if (type != null) idiomTypeLabel(l10n, type),
    if (region != null) idiomRegionLabel(l10n, region),
    if (categoryName != null && categoryName.trim().isNotEmpty)
      categoryName.trim(),
  ];
  if (parts.isEmpty) return null;
  return parts.join(' • ');
}
