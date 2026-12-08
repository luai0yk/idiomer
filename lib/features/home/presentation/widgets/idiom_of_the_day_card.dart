import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_detail_entity.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_metadata_l10n.dart';
import 'package:idiomer/features/settings/domain/entities/app_settings.dart';
import 'package:idiomer/shared/widgets/buttons/my_favorite_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Featured editorial card on Home showcasing the daily idiom.
class IdiomOfTheDayCard extends StatelessWidget {
  final IdiomDetailEntity idiom;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const IdiomOfTheDayCard({
    super.key,
    required this.idiom,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final showTranslation = SettingsHelper.watchShowTranslation(context);
    final tapAction = SettingsHelper.watchIdiomTapAction(context);

    final primary = colorScheme.primary;
    final onPrimary = colorScheme.onPrimary;
    final categoryName = idiom.categories.firstOrNull?.localizedName(
      isArabic: isArabic,
    );

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      color: primary,
      onTap: onTap,
      child: Stack(
        children: [
          Positioned(
            top: context.setSize(26),
            left: -context.setSize(12),
            child: Transform.rotate(
              angle: -0.1,
              child: MyIcon(
                icon: AppIcons.quoteUp,
                size: context.setSize(84),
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
                size: context.setSize(88),
                color: onPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: context.insetsAllL,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildTopRow(context, l10n, textTheme, onPrimary),
                context.verticalSpace(18),
                Text(
                  idiom.englishText,
                  textAlign: .center,
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: onPrimary,
                    height: 1.25,
                  ),
                ),
                if (showTranslation && idiom.arabicText.trim().isNotEmpty) ...[
                  context.verticalSpace(4),
                  Text(
                    idiom.arabicText,
                    textAlign: .center,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
                context.verticalSpace(18),
                _buildFooterRow(
                  context,
                  l10n,
                  textTheme,
                  onPrimary,
                  categoryName,
                  tapAction,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopRow(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme textTheme,
    Color onPrimary,
  ) {
    final metadataLabel = idiomTypeRegionLabel(l10n, idiom.type, idiom.region);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Wrap(
            spacing: context.spaceXs,
            runSpacing: context.spaceXs,
            children: [
              _buildBadgePill(
                context,
                l10n.idiomOfTheDay,
                textTheme,
                onPrimary,
              ),
              _buildBadgePill(context, metadataLabel, textTheme, onPrimary),
            ],
          ),
        ),
        context.horizontalSpace(8),
        MyFavoriteButton(
          initialIsFavorite: idiom.isFavorite,
          iconColor: onPrimary,
          iconSize: context.iconS,
          buttonSize: context.setSize(24),
          onChanged: (_) => onToggleFavorite(),
        ),
      ],
    );
  }

  Widget _buildBadgePill(
    BuildContext context,
    String label,
    TextTheme textTheme,
    Color onPrimary,
  ) {
    return MyCard.filled(
      color: onPrimary.withValues(alpha: 0.14),
      borderRadius: context.brCircular,
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceS,
        vertical: context.spaceXs,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.labelSmall?.copyWith(
          color: onPrimary.withValues(alpha: 0.95),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFooterRow(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme textTheme,
    Color onPrimary,
    String? categoryName,
    IdiomTapAction tapAction,
  ) {
    final isShareAction = tapAction == IdiomTapAction.share;
    return Row(
      children: [
        if (categoryName != null)
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _buildBadgePill(
                context,
                categoryName,
                textTheme,
                onPrimary,
              ),
            ),
          )
        else
          const Spacer(),
        context.horizontalSpace(8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isShareAction ? l10n.shareIdiom : l10n.viewDetails,
              style: textTheme.labelMedium?.copyWith(
                color: onPrimary.withValues(alpha: 0.95),
                fontWeight: FontWeight.w700,
              ),
            ),
            context.horizontalSpace(4),
            MyIcon(
              icon: isShareAction
                  ? AppIcons.share
                  : AppIcons.arrowForward(context),
              size: context.iconXs,
              color: onPrimary.withValues(alpha: 0.95),
            ),
          ],
        ),
      ],
    );
  }
}
