import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_assets.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/images/my_image.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Editorial brand hero card for [DbSetupPage], matching the signature gradient
/// aesthetic of [IdiomOfTheDayCard] and [IdiomDetailHeroCard].
class DbSetupHeroCard extends StatelessWidget {
  const DbSetupHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;

    final primary = colorScheme.primary;
    final tertiary = colorScheme.tertiary;
    final onPrimary = colorScheme.onPrimary;

    final cardGradient = LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      stops: const [0.0, 0.65, 1.0],
      colors: [
        primary,
        Color.lerp(primary, tertiary, 0.14) ?? primary,
        Color.lerp(primary, tertiary, 0.28) ?? primary,
      ],
    );

    return MyCard.elevated(
      gradient: cardGradient,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      customShadow: [
        BoxShadow(
          color: primary.withValues(alpha: 0.24),
          blurRadius: context.setSize(22),
          offset: Offset(0, context.setSize(10)),
        ),
      ],
      child: Stack(
        children: [
          PositionedDirectional(
            top: -context.setSize(38),
            end: -context.setSize(30),
            child: Container(
              width: context.setSize(148),
              height: context.setSize(148),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    onPrimary.withValues(alpha: 0.14),
                    onPrimary.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: context.setSize(22),
            left: -context.setSize(12),
            child: Transform.rotate(
              angle: -0.1,
              child: MyIcon(
                icon: AppIcons.quoteUp,
                size: context.setSize(80),
                color: onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -context.setSize(14),
            right: context.setSize(6),
            child: Transform.rotate(
              angle: -0.08,
              child: MyIcon(
                icon: AppIcons.quoteDown,
                size: context.setSize(84),
                color: onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.spaceL,
              vertical: context.spaceXl,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MyCard.filled(
                    color: onPrimary.withValues(alpha: 0.14),
                    borderRadius: context.brCircular,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.spaceM,
                      vertical: context.spaceXs + context.spaceXxs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MyIcon(
                          icon: AppIcons.idiomsFilled,
                          size: context.iconXs,
                          color: onPrimary.withValues(alpha: 0.95),
                        ),
                        context.horizontalSpace(6),
                        Flexible(
                          child: Text(
                            l10n.dbSetupBadgeLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: onPrimary.withValues(alpha: 0.95),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  context.verticalSpace(14),
                  MyImage.asset(
                    asset: AppAssets.appIconDark,
                    color: onPrimary,
                    width: context.setSize(196),
                    height: context.setSize(58),
                    fit: BoxFit.cover,
                  ),
                  context.verticalSpace(8),
                  Text(
                    l10n.dbSetupSubtitle,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: onPrimary.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
