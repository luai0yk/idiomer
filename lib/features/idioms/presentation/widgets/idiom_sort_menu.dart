import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/shared/widgets/buttons/my_popup_menu.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Compact, borderless sort popup menu placed below the floating search bar so
/// it scrolls with the idiom list instead of staying attached to search.
class IdiomSortMenu extends StatelessWidget {
  final IdiomSortOption sortOption;
  final bool enabled;
  final ValueChanged<IdiomSortOption> onSelected;
  final EdgeInsetsGeometry? padding;

  const IdiomSortMenu({
    super.key,
    required this.sortOption,
    this.enabled = true,
    required this.onSelected,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    final iconColor = enabled
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.45);
    final textColor = enabled
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.45);
    final arrowColor = enabled
        ? colorScheme.onSurfaceVariant
        : colorScheme.onSurfaceVariant.withValues(alpha: 0.45);

    return Padding(
      padding:
          padding ??
          EdgeInsets.fromLTRB(
            context.spaceM,
            0,
            context.spaceM,
            context.spaceXs,
          ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: MyPopupMenu<IdiomSortOption>(
          initialValue: sortOption,
          enabled: enabled,
          tooltip: l10n.sortBy,
          borderRadius: context.brM,
          offset: Offset(0, context.setSize(32)),
          onSelected: onSelected,
          items: [
            MyPopupMenuItem(
              value: IdiomSortOption.mostPopular,
              label: l10n.sortMostPopular,
              isSelected: sortOption == IdiomSortOption.mostPopular,
            ),
            MyPopupMenuItem(
              value: IdiomSortOption.leastPopular,
              label: l10n.sortLeastPopular,
              isSelected: sortOption == IdiomSortOption.leastPopular,
            ),
            MyPopupMenuItem(
              value: IdiomSortOption.aToZ,
              label: l10n.sortAZ,
              isSelected: sortOption == IdiomSortOption.aToZ,
            ),
            MyPopupMenuItem(
              value: IdiomSortOption.zToA,
              label: l10n.sortZA,
              isSelected: sortOption == IdiomSortOption.zToA,
            ),
          ],
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.spaceXs,
              vertical: context.spaceXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MyIcon(
                  icon: AppIcons.sort,
                  size: context.iconS,
                  color: iconColor,
                ),
                context.horizontalSpace(6),
                Flexible(
                  child: Text(
                    _sortLabel(l10n, sortOption),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                context.horizontalSpace(4),
                MyIcon(
                  icon: AppIcons.arrowDown,
                  size: context.iconXs,
                  color: arrowColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _sortLabel(AppLocalizations l10n, IdiomSortOption option) {
    return switch (option) {
      IdiomSortOption.aToZ => l10n.sortAZ,
      IdiomSortOption.zToA => l10n.sortZA,
      IdiomSortOption.mostPopular => l10n.sortMostPopular,
      IdiomSortOption.leastPopular => l10n.sortLeastPopular,
    };
  }
}
