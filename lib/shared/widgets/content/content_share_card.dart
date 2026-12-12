import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_assets.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/content_metadata_l10n.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/images/my_image.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

/// Designed editorial card previewing a content entry, translation, definition,
/// and example for image capture and sharing.
class ContentShareCard extends StatelessWidget {
  final ContentDetailEntity content;
  final GlobalKey? boundaryKey;
  final Animation<double>? animation;
  final double? maxWidth;
  final bool? showContentTranslation;
  final bool? showDetailsTranslation;

  const ContentShareCard({
    super.key,
    required this.content,
    this.boundaryKey,
    this.animation,
    this.maxWidth,
    this.showContentTranslation,
    this.showDetailsTranslation,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final defaultShowTranslation = SettingsHelper.watchShowTranslation(context);
    final effectiveShowContentTranslation =
        showContentTranslation ?? defaultShowTranslation;
    final effectiveShowDetailsTranslation =
        showDetailsTranslation ?? defaultShowTranslation;

    final cardWidth = maxWidth ?? context.setSize(360);
    final primary = colorScheme.primary;
    final onPrimary = colorScheme.onPrimary;
    final primaryDefinition = content.definitions.firstOrNull;
    final primaryExample = content.examples.firstOrNull;
    final primaryCategory = content.categories.firstOrNull;

    // Keep the captured boundary square-edged (no borderRadius or outer shadow)
    // while clipping the on-screen preview with rounded corners outside it.
    Widget captureContent = Container(
      width: double.infinity,
      color: primary,
      child: Stack(
        clipBehavior: Clip.hardEdge,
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
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(
                  context,
                  l10n,
                  textTheme,
                  onPrimary,
                  primaryCategory?.localizedName(isArabic: isArabic),
                ),
                context.verticalSpace(16),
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
                _AnimatedTranslationSection(
                  visible:
                      effectiveShowContentTranslation &&
                      content.arabicText.trim().isNotEmpty,
                  child: Padding(
                    padding: EdgeInsets.only(top: context.setSize(6)),
                    child: Text(
                      content.arabicText,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: onPrimary.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ),
                if (primaryDefinition != null) ...[
                  context.verticalSpace(18),
                  _buildFrostedPanel(
                    context: context,
                    watermarkLabel: l10n.meaning,
                    englishText: primaryDefinition.englishMeaning,
                    arabicText: effectiveShowDetailsTranslation
                        ? primaryDefinition.arabicMeaning
                        : null,
                    italicEnglish: false,
                    fillAlpha: 0.13,
                    textTheme: textTheme,
                    onPrimary: onPrimary,
                  ),
                ],
                if (primaryExample != null) ...[
                  context.verticalSpace(12),
                  _buildFrostedPanel(
                    context: context,
                    watermarkLabel: l10n.example,
                    englishText: '"${primaryExample.englishSentence}"',
                    arabicText: effectiveShowDetailsTranslation
                        ? primaryExample.arabicSentence
                        : null,
                    italicEnglish: true,
                    fillAlpha: 0.10,
                    textTheme: textTheme,
                    onPrimary: onPrimary,
                  ),
                ],
                context.verticalSpace(14),
                _buildFooter(context, l10n, textTheme, onPrimary),
              ],
            ),
          ),
        ],
      ),
    );

    if (boundaryKey != null) {
      captureContent = RepaintBoundary(key: boundaryKey, child: captureContent);
    }

    Widget card = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: cardWidth),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: context.brXl,
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.24),
              blurRadius: context.setSize(22),
              offset: Offset(0, context.setSize(10)),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: context.brXl, child: captureContent),
      ),
    );

    if (animation != null) {
      final curved = CurvedAnimation(
        parent: animation!,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      card = FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: card,
        ),
      );
    }

    return card;
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme textTheme,
    Color onPrimary,
    String? categoryName,
  ) {
    final metadataLabel = contentTypeRegionLabel(
      l10n,
      content.type,
      content.region,
    );

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Wrap(
        spacing: context.spaceXs,
        runSpacing: context.spaceXs,
        alignment: WrapAlignment.start,
        children: [
          _buildHeaderPill(context, metadataLabel, textTheme, onPrimary),
          if (categoryName != null)
            _buildHeaderPill(context, categoryName, textTheme, onPrimary),
        ],
      ),
    );
  }

  Widget _buildHeaderPill(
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

  Widget _buildFrostedPanel({
    required BuildContext context,
    required String watermarkLabel,
    required String englishText,
    required String? arabicText,
    required bool italicEnglish,
    required double fillAlpha,
    required TextTheme textTheme,
    required Color onPrimary,
  }) {
    final fontStyle = italicEnglish ? FontStyle.italic : FontStyle.normal;
    final highlightColor = onPrimary.withValues(alpha: 0.7);
    final hasArabic = arabicText != null && arabicText.trim().isNotEmpty;

    return MyCard.bordered(
      color: onPrimary.withValues(alpha: fillAlpha),
      borderColor: onPrimary.withValues(alpha: 0.2),
      borderRadius: context.brL,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            bottom: -context.setSize(6),
            left: context.setSize(10),
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: SelectionContainer.disabled(
                  child: Text(
                    watermarkLabel,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: textTheme.displayLarge?.copyWith(
                      fontSize: context.setSize(42),
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: onPrimary.withValues(alpha: 0.06),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: context.insetsAllM,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HighlightedMarkupText(
                  englishText,
                  textDirection: TextDirection.ltr,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontStyle: fontStyle,
                    color: onPrimary.withValues(alpha: 0.94),
                    height: 1.4,
                  ),
                  highlightStyle: textTheme.bodyMedium?.copyWith(
                    fontStyle: fontStyle,
                    color: onPrimary,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: highlightColor,
                    height: 1.4,
                  ),
                ),
                _AnimatedTranslationSection(
                  visible: hasArabic,
                  child: Padding(
                    padding: EdgeInsets.only(top: context.setSize(6)),
                    child: HighlightedMarkupText(
                      arabicText ?? '',
                      textDirection: TextDirection.rtl,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: onPrimary.withValues(alpha: 0.86),
                        height: 1.4,
                      ),
                      highlightStyle: textTheme.bodySmall?.copyWith(
                        color: onPrimary,
                        fontWeight: FontWeight.w800,
                        decoration: TextDecoration.underline,
                        decorationColor: highlightColor,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(
    BuildContext context,
    AppLocalizations l10n,
    TextTheme textTheme,
    Color onPrimary,
  ) {
    // app_icon.png has the wordmark centered inside transparent margins (~3/4 width),
    // so overflow-clipping at 4/3x width reveals the wordmark cleanly.
    final logoHeight = context.setSize(18);
    final logoWidth = logoHeight * 3;
    final assetSize = logoHeight * 4;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 1, color: onPrimary.withValues(alpha: 0.14)),
        context.verticalSpace(10),
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              l10n.sharedVia,
              textAlign: TextAlign.center,
              style: textTheme.labelSmall?.copyWith(
                color: onPrimary.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
              ),
            ),
            context.horizontalSpace(4),
            SizedBox(
              width: logoWidth,
              height: logoHeight,
              child: ClipRect(
                child: OverflowBox(
                  minWidth: assetSize,
                  maxWidth: assetSize,
                  minHeight: assetSize,
                  maxHeight: assetSize,
                  child: MyImage.asset(
                    asset: AppAssets.appIcon,
                    color: onPrimary.withValues(alpha: 0.85),
                    width: assetSize,
                    height: assetSize,
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
            ),
          ],
        ),
        context.verticalSpace(2),
        Text(
          AppConstants.appUrl,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: textTheme.labelSmall?.copyWith(
            color: onPrimary.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}

class _AnimatedTranslationSection extends StatelessWidget {
  final bool visible;
  final Widget child;

  const _AnimatedTranslationSection({
    required this.visible,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppDurations.fast,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppDurations.fast,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.topCenter,
          children: [...previousChildren, ?currentChild],
        ),
        child: visible
            ? KeyedSubtree(key: const ValueKey('visible'), child: child)
            : const SizedBox.shrink(key: ValueKey('hidden')),
      ),
    );
  }
}
