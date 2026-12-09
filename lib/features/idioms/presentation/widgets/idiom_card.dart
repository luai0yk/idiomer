import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_entity.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_metadata_l10n.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// List card displaying an idiom, its Arabic translation, an optional
/// highlighted usage example, and a bottom metadata row with type/region and
/// flashcard / favorite status indicators.
class IdiomCard extends StatelessWidget {
  final IdiomEntity idiom;
  final VoidCallback onTap;

  const IdiomCard({super.key, required this.idiom, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final l10n = context.l10n;
    final appDirection = Directionality.of(context);
    final showTranslation = SettingsHelper.watchShowTranslation(context);

    final example = idiom.englishExample?.trim();
    final hasExample = example != null && example.isNotEmpty;
    final metadataLabel = idiomTypeRegionLabel(l10n, idiom.type, idiom.region);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: MyCard.filled(
        borderRadius: context.brXl,
        padding: context.insetsAllL,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              idiom.englishText,
              textDirection: TextDirection.ltr,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
                height: 1.3,
              ),
            ),
            if (showTranslation && idiom.arabicText.trim().isNotEmpty) ...[
              context.verticalSpace(4),
              Text(
                idiom.arabicText,
                textDirection: TextDirection.rtl,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ],
            if (hasExample) ...[
              context.verticalSpace(12),
              MyCard.bordered(
                color: Color.alphaBlend(
                  colorScheme.primary.withValues(alpha: 0.045),
                  colorScheme.surfaceContainer,
                ),
                borderColor: colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: context.brL,
                padding: EdgeInsets.symmetric(
                  horizontal: context.spaceM,
                  vertical: context.spaceS + context.spaceXxs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: context.spaceXxs),
                      child: MyIcon(
                        icon: AppIcons.quoteUp,
                        size: context.iconS,
                        color: colorScheme.primary.withValues(alpha: 0.7),
                      ),
                    ),
                    context.horizontalSpace(8),
                    Expanded(
                      child: HighlightedMarkupText(
                        '"$example"',
                        textDirection: TextDirection.ltr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                        highlightStyle: textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            context.verticalSpace(8),
            Directionality(
              textDirection: appDirection,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      metadataLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: context.setSize(10.5),
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                  ),
                  if (idiom.isInFlashcards) ...[
                    context.horizontalSpace(8),
                    MyIcon(
                      icon: AppIcons.flashcardsFilled,
                      size: context.iconXs,
                      color: colorScheme.primary,
                    ),
                  ],
                  if (idiom.isFavorite) ...[
                    context.horizontalSpace(idiom.isInFlashcards ? 6 : 8),
                    MyIcon(
                      icon: AppIcons.favoriteFilled,
                      size: context.iconXs,
                      color: extendedColors.danger.color,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
