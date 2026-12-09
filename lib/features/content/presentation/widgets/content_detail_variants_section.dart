import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/content_metadata_l10n.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

/// Horizontally scrollable row of alternative English surface variant chips.
class ContentDetailVariantsSection extends StatelessWidget {
  final List<ContentVariantEntity> variants;
  final String? activeUtteranceId;
  final void Function(ContentVariantEntity variant) onVariantTap;

  const ContentDetailVariantsSection({
    super.key,
    required this.variants,
    required this.activeUtteranceId,
    required this.onVariantTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < variants.length; i++) ...[
            if (i > 0) context.horizontalSpace(8),
            _VariantChip(
              variant: variants[i],
              isSpeaking: activeUtteranceId == 'var_${variants[i].id}',
              textTheme: textTheme,
              colorScheme: colorScheme,
              l10n: l10n,
              onTap: () => onVariantTap(variants[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _VariantChip extends StatelessWidget {
  final ContentVariantEntity variant;
  final bool isSpeaking;
  final TextTheme textTheme;
  final ColorScheme colorScheme;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  const _VariantChip({
    required this.variant,
    required this.isSpeaking,
    required this.textTheme,
    required this.colorScheme,
    required this.l10n,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final showRegionTag =
        variant.region != null && variant.region != ContentRegion.both;

    return MyCard.bordered(
      color: isSpeaking
          ? colorScheme.primaryContainer.withValues(alpha: 0.55)
          : colorScheme.surfaceContainer,
      borderColor: isSpeaking
          ? colorScheme.primary.withValues(alpha: 0.4)
          : colorScheme.outlineVariant.withValues(alpha: 0.5),
      borderRadius: context.brL,
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceM,
        vertical: context.spaceS,
      ),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            variant.variantText,
            textDirection: TextDirection.ltr,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: isSpeaking ? colorScheme.primary : colorScheme.onSurface,
            ),
          ),
          if (showRegionTag) ...[
            context.horizontalSpace(6),
            Text(
              contentRegionLabel(l10n, variant.region!),
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
