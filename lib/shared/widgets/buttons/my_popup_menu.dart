import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

class MyPopupMenuItem<T> {
  final T? value;
  final String label;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;
  final bool enabled;
  final bool isSelected;

  const MyPopupMenuItem({
    this.value,
    required this.label,
    this.icon,
    this.color,
    this.onTap,
    this.enabled = true,
    this.isSelected = false,
  });
}

class MyPopupMenu<T> extends StatelessWidget {
  final List<MyPopupMenuItem<T>> items;
  final void Function(T)? onSelected;
  final Widget? child;
  final T? initialValue;
  final bool enabled;
  final BorderRadius? borderRadius;
  final IconData? icon;
  final Color? iconColor;
  final String? tooltip;
  final Offset offset;
  final ShapeBorder? shape;
  final Color? color;
  final double? elevation;
  final Clip clipBehavior;
  final EdgeInsetsGeometry menuPadding;
  final bool useRootNavigator;

  const MyPopupMenu({
    super.key,
    required this.items,
    this.onSelected,
    this.child,
    this.initialValue,
    this.enabled = true,
    this.borderRadius,
    this.icon,
    this.iconColor,
    this.tooltip,
    this.offset = Offset.zero,
    this.shape,
    this.color,
    this.elevation,
    this.clipBehavior = Clip.antiAlias,
    this.menuPadding = EdgeInsets.zero,
    this.useRootNavigator = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return PopupMenuButton<T>(
      initialValue: initialValue,
      enabled: enabled,
      borderRadius: borderRadius,
      icon: child != null
          ? null
          : MyIcon(icon: icon ?? AppIcons.more, color: iconColor),
      style: child != null
          ? null
          : ButtonStyle(
              splashFactory: InkRipple.splashFactory,
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: context.brCircular),
              ),
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            ),
      tooltip: tooltip,
      offset: offset,
      clipBehavior: clipBehavior,
      menuPadding: menuPadding,
      useRootNavigator: useRootNavigator,
      shape:
          shape ??
          RoundedRectangleBorder(
            borderRadius: context.brXl,
            side: BorderSide(
              width: context.setSize(0.4),
              color: colorScheme.outlineVariant,
            ),
          ),
      color: color ?? colorScheme.surface,
      elevation: elevation ?? context.elevationXl,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      onSelected: (value) {
        onSelected?.call(value);
      },
      itemBuilder: (BuildContext context) {
        return items.map((MyPopupMenuItem<T> item) {
          final itemColor = !item.enabled
              ? colorScheme.onSurface.withValues(alpha: 0.38)
              : (item.color ??
                    (item.isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurface));
          return PopupMenuItem<T>(
            value: item.value,
            enabled: item.enabled,
            onTap: item.enabled ? item.onTap : null,
            child: Row(
              children: [
                if (item.icon != null) ...[
                  MyIcon(
                    icon: item.icon!,
                    color: itemColor,
                    size: context.iconM,
                  ),
                  SizedBox(width: context.spaceS),
                ],
                Expanded(
                  child: Text(
                    item.label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: itemColor,
                      fontWeight: item.isSelected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
                if (item.isSelected) ...[
                  SizedBox(width: context.spaceS),
                  MyIcon(
                    icon: AppIcons.check,
                    color: itemColor,
                    size: context.iconS,
                  ),
                ],
              ],
            ),
          );
        }).toList();
      },
      child: child,
    );
  }
}
