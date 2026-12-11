import 'package:flutter/material.dart';
import 'package:idiomer/app/theme/extended_colors.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/content_metadata_l10n.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Compact 2-column grid on Home for jumping into Idioms, Expressions, Slang,
/// Proverbs, and Sayings in Explore.
class HomeContentTypesSection extends StatelessWidget {
  final ValueChanged<ContentType> onTapType;

  const HomeContentTypesSection({super.key, required this.onTapType});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final items = ContentType.values;

    return Padding(
      padding: context.insetsHorizontalM,
      child: Column(
        children: [
          for (int i = 0; i < items.length; i += 2) ...[
            if (i > 0) context.verticalSpace(10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _TypeCard(
                      label: contentTypePluralLabel(l10n, items[i]),
                      accent: _accentForType(
                        items[i],
                        colorScheme,
                        extendedColors,
                      ),
                      onTap: () => onTapType(items[i]),
                    ),
                  ),
                  context.horizontalSpace(10),
                  if (i + 1 < items.length)
                    Expanded(
                      child: _TypeCard(
                        label: contentTypePluralLabel(l10n, items[i + 1]),
                        accent: _accentForType(
                          items[i + 1],
                          colorScheme,
                          extendedColors,
                        ),
                        onTap: () => onTapType(items[i + 1]),
                      ),
                    )
                  else
                    const Expanded(child: SizedBox.shrink()),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _accentForType(
    ContentType type,
    ColorScheme colorScheme,
    ExtendedColors extendedColors,
  ) {
    return switch (type) {
      ContentType.idiom => colorScheme.primary,
      ContentType.expression => extendedColors.info.color,
      ContentType.slang => extendedColors.warning.color,
      ContentType.proverb => extendedColors.success.color,
      ContentType.saying => colorScheme.tertiary,
    };
  }
}

class _TypeCard extends StatelessWidget {
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _TypeCard({
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyCard.bordered(
      color: Color.alphaBlend(
        accent.withValues(alpha: 0.08),
        colorScheme.surfaceContainerLow,
      ),
      borderColor: accent.withValues(alpha: 0.22),
      borderRadius: context.brXl * 0.85,
      padding: context.insetsAllM,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          context.horizontalSpace(6),
          MyIcon(
            icon: AppIcons.arrowForward(context),
            color: accent,
            size: context.iconS,
          ),
        ],
      ),
    );
  }
}
