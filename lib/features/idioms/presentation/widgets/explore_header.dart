import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/animations/my_animated_scale_fade_switcher.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/appbars/sliver_header_delegate.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';

/// Fixed title bar for Explore and Favorites pages, positioned above the
/// scrollable [CustomScrollView] so the floating search bar never slides behind it.
class ExploreFixedHeader extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final List<Widget> actions;
  final bool showBottomBorder;

  const ExploreFixedHeader({
    super.key,
    this.title,
    this.trailing,
    this.actions = const [],
    this.showBottomBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MyGradientHeader(
      title: title ?? l10n.explore,
      showBottomBorder: showBottomBorder,
      actions: [?trailing, ...actions],
    );
  }
}

/// Floating search-and-filter sliver using [MySliverHeader] / [SliverHeaderDelegate]
/// that scrolls away with the list and reappears immediately on reverse scroll.
class ExploreSearchHeader extends StatelessWidget {
  static double barHeight(BuildContext context) => context.setSize(68);
  final bool searchEnabled;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final bool hasFilters;
  final int activeFilterCount;
  final VoidCallback onOpenFilterSheet;

  const ExploreSearchHeader({
    super.key,
    this.searchEnabled = true,
    required this.searchController,
    required this.onSearchChanged,
    this.hasFilters = true,
    this.activeFilterCount = 0,
    required this.onOpenFilterSheet,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final primary = colorScheme.primary;
    final totalHeight = barHeight(context);

    return MySliverHeader(
      height: totalHeight,
      floating: true,
      pinned: false,
      withBlur: false,
      isElevated: false,
      backgroundColor: colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.spaceM,
          context.spaceXs,
          context.spaceM,
          context.spaceS,
        ),
        child: Center(
          child: MyTextField(
            controller: searchController,
            isSearch: true,
            enabled: searchEnabled,
            hintText: l10n.search,
            onChanged: onSearchChanged,
            suffixWidget: _buildSuffixWidget(
              context,
              primary,
              colorScheme,
              textTheme,
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffixWidget(
    BuildContext context,
    Color primary,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final l10n = context.l10n;
    if (!hasFilters) return null;

    final hasActiveFilters = activeFilterCount > 0;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        MyIconButton.ghost(
          icon: AppIcons.filter,
          tooltip: l10n.filterIdioms,
          buttonSize: context.setSize(38),
          iconSize: context.iconM,
          disabled: !searchEnabled,
          iconColor: hasActiveFilters ? primary : colorScheme.onSurfaceVariant,
          onPressed: searchEnabled ? onOpenFilterSheet : null,
        ),
        PositionedDirectional(
          top: context.setSize(2),
          end: context.setSize(2),
          child: IgnorePointer(
            child: MyAnimatedScaleFadeSwitcher(
              child: hasActiveFilters
                  ? Container(
                      key: ValueKey<int>(activeFilterCount),
                      constraints: BoxConstraints(
                        minWidth: context.setSize(16),
                        minHeight: context.setSize(16),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.spaceXxs,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: context.brCircular,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$activeFilterCount',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimary,
                          fontSize: context.setSize(10),
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey<int>(0)),
            ),
          ),
        ),
      ],
    );
  }
}
