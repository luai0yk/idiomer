import 'package:flutter/material.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/cards/square_option_card.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/tiles/my_expansion_tile.dart';

class OptionCardItem<T> {
  final T value;
  final String label;
  final IconData icon;

  const OptionCardItem({
    required this.value,
    required this.label,
    required this.icon,
  });
}

/// Expandable tile presenting a horizontal row of [SquareOptionCard] choices.
class ExpandableOptionCard<T> extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String selectedLabel;
  final T selectedValue;
  final List<OptionCardItem<T>> options;
  final ValueChanged<T> onSelect;
  final bool enabled;

  const ExpandableOptionCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.selectedLabel,
    required this.selectedValue,
    required this.options,
    required this.onSelect,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return MyExpansionTile(
      enabled: enabled,
      title: title,
      subtitle: selectedLabel,
      subtitleStyle: textTheme.bodySmall?.copyWith(
        color: colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
      leading: IconBadge(icon: icon, color: iconColor),
      backgroundColor: colorScheme.surfaceContainer,
      collapsedBackgroundColor: colorScheme.surfaceContainer,
      borderRadius: context.brXl,
      childrenPadding: EdgeInsets.fromLTRB(
        context.spaceM,
        context.spaceXs,
        context.spaceM,
        context.spaceM,
      ),
      children: [
        Row(
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) context.horizontalSpace(8),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: context.setSize(124),
                      maxHeight: context.setSize(124),
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: SquareOptionCard(
                        icon: options[i].icon,
                        label: options[i].label,
                        isSelected: options[i].value == selectedValue,
                        onTap: () => onSelect(options[i].value),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
