import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/content_metadata_l10n.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Editorial hero card at the top of [ContentDetailPage] showcasing the entry,
/// its Arabic translation, category pills, and copy/speak actions.
class ContentDetailHeroCard extends StatelessWidget {
  final ContentDetailEntity content;
  final VoidCallback onCopy;
  final VoidCallback? onSpeak;
  final bool isSpeaking;

  const ContentDetailHeroCard({
    super.key,
    required this.content,
    required this.onCopy,
    this.onSpeak,
    this.isSpeaking = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final showTranslation = SettingsHelper.watchShowTranslation(context);

    final primary = colorScheme.primary;
    final onPrimary = colorScheme.onPrimary;

    return MyCard.filled(
      color: primary,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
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
                _buildActionsRow(l10n, textTheme, onPrimary, context),
                context.verticalSpace(18),
                Text(
                  content.englishText,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: onPrimary,
                    height: 1.25,
                  ),
                ),
                if (showTranslation &&
                    content.arabicText.trim().isNotEmpty) ...[
                  context.verticalSpace(6),
                  Text(
                    content.arabicText,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
                if (content.categories.isNotEmpty) ...[
                  context.verticalSpace(18),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: context.spaceS,
                      runSpacing: context.spaceS,
                      children: [
                        for (final category in content.categories)
                          _buildCategoryChip(
                            context,
                            category.localizedName(isArabic: isArabic),
                            textTheme,
                            onPrimary,
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsRow(
    AppLocalizations l10n,
    TextTheme textTheme,
    Color onPrimary,
    BuildContext context,
  ) {
    final metadataLabel = contentTypeRegionLabel(
      l10n,
      content.type,
      content.region,
    );
    return Row(
      children: [
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _buildCategoryChip(
              context,
              metadataLabel,
              textTheme,
              onPrimary,
            ),
          ),
        ),
        context.horizontalSpace(8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyIconButton.ghost(
              icon: AppIcons.copy,
              iconColor: onPrimary,
              tooltip: l10n.copy,
              autoLoading: false,
              onPressed: onCopy,
              iconSize: context.iconS,
              buttonSize: context.setSize(24),
            ),
            if (onSpeak != null) ...[
              context.horizontalSpace(2),
              MyIconButton.ghost(
                icon: isSpeaking ? AppIcons.stop : AppIcons.volume,
                iconColor: onPrimary,
                tooltip: isSpeaking ? l10n.stop : l10n.listen,
                autoLoading: false,
                onPressed: onSpeak,
                iconSize: context.iconS,
                buttonSize: context.setSize(24),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryChip(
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
}
