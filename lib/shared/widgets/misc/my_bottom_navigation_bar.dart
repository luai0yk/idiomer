import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';

enum MyBottomNavigationBarDisplayMode {
  /// Always display both icon and title for all items.
  both,

  /// Always display only the icon for all items.
  iconOnly,

  /// Always display only the title for all items.
  titleOnly,

  /// Displays icon for all items, but displays the title only when selected.
  /// (Unselected items show icon only; selected item shows both icon and title).
  showSelectedTitle,

  /// Displays icon for all items, but hides the title when selected.
  /// (Unselected items show both icon and title; selected item shows icon only).
  hideSelectedTitle,

  /// Displays title for all items, but displays the icon only when selected.
  /// (Unselected items show title only; selected item shows both icon and title).
  showSelectedIcon,

  /// Displays title for all items, but hides the icon when selected.
  /// (Unselected items show both icon and title; selected item shows title only).
  hideSelectedIcon,

  /// Displays only the icon when unselected, and switches to only the title when selected.
  iconToTitle,

  /// Displays only the title when unselected, and switches to only the icon when selected.
  titleToIcon,
}

extension MyBottomNavigationBarDisplayModeX
    on MyBottomNavigationBarDisplayMode {
  /// Whether the icon should be displayed for the given selection state.
  bool shouldShowIcon({required bool isSelected}) {
    switch (this) {
      case MyBottomNavigationBarDisplayMode.both:
      case MyBottomNavigationBarDisplayMode.iconOnly:
      case MyBottomNavigationBarDisplayMode.showSelectedTitle:
      case MyBottomNavigationBarDisplayMode.hideSelectedTitle:
        return true;
      case MyBottomNavigationBarDisplayMode.titleOnly:
        return false;
      case MyBottomNavigationBarDisplayMode.showSelectedIcon:
      case MyBottomNavigationBarDisplayMode.titleToIcon:
        return isSelected;
      case MyBottomNavigationBarDisplayMode.hideSelectedIcon:
      case MyBottomNavigationBarDisplayMode.iconToTitle:
        return !isSelected;
    }
  }

  /// Whether the title should be displayed for the given selection state.
  bool shouldShowTitle({required bool isSelected}) {
    switch (this) {
      case MyBottomNavigationBarDisplayMode.both:
      case MyBottomNavigationBarDisplayMode.titleOnly:
      case MyBottomNavigationBarDisplayMode.showSelectedIcon:
      case MyBottomNavigationBarDisplayMode.hideSelectedIcon:
        return true;
      case MyBottomNavigationBarDisplayMode.iconOnly:
        return false;
      case MyBottomNavigationBarDisplayMode.showSelectedTitle:
      case MyBottomNavigationBarDisplayMode.iconToTitle:
        return isSelected;
      case MyBottomNavigationBarDisplayMode.hideSelectedTitle:
      case MyBottomNavigationBarDisplayMode.titleToIcon:
        return !isSelected;
    }
  }
}

enum MyBottomNavigationBarAnimation { none, bounce, slide, scale }

enum MyBottomNavigationBarItemOrientation { vertical, horizontal }

class MyBottomNavigationBarItem {
  final String title;
  final Widget icon;
  final Widget? selectedIcon;

  const MyBottomNavigationBarItem({
    required this.title,
    required this.icon,
    this.selectedIcon,
  });
}

class MyBottomNavigationBar extends StatefulWidget {
  // Navigation Bar Properties
  final List<MyBottomNavigationBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onItemSelected;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final BoxBorder? border;
  final BorderRadiusGeometry? borderRadius;
  final double? elevation;
  final bool expandItems;
  final bool withBlur;

  // Item Properties
  final MyBottomNavigationBarDisplayMode displayMode;
  final MyBottomNavigationBarItemOrientation itemOrientation;
  final MyBottomNavigationBarAnimation itemAnimation;
  final double? itemHeight;
  final Color? selectedForegroundColor;
  final Color? unselectedForegroundColor;
  final Color? selectedBackgroundColor;
  final Color? unselectedBackgroundColor;
  final BoxBorder? itemBorder;
  final BorderRadiusGeometry? itemBorderRadius;
  final double? unselectedIconSize;
  final double? selectedIconSize;
  final TextStyle? unselectedLabelStyle;
  final TextStyle? selectedLabelStyle;

  const MyBottomNavigationBar({
    super.key,
    // Navigation Bar Properties
    required this.items,
    required this.currentIndex,
    required this.onItemSelected,
    this.height,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.border,
    this.borderRadius,
    this.elevation,
    this.expandItems = false,
    this.withBlur = true,

    // Item Properties
    this.displayMode = MyBottomNavigationBarDisplayMode.both,
    this.itemOrientation = MyBottomNavigationBarItemOrientation.vertical,
    this.itemAnimation = MyBottomNavigationBarAnimation.scale,
    this.itemHeight,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.itemBorder,
    this.itemBorderRadius,
    this.unselectedIconSize,
    this.selectedIconSize,
    this.unselectedLabelStyle,
    this.selectedLabelStyle,
  });

  @override
  State<MyBottomNavigationBar> createState() => _MyBottomNavigationBarState();
}

class _MyBottomNavigationBarState extends State<MyBottomNavigationBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<GlobalKey> _keys;
  final GlobalKey _rowKey = GlobalKey();

  late List<double> _itemStartValues;
  late List<double> _itemCurrentValues;

  Rect? _fromIndicatorRect;
  Rect? _lastPaintedIndicatorRect;
  int _layoutVersion = 0;

  TextDirection? _lastDirectionality;
  Locale? _lastLocale;
  Size? _lastSize;

  Duration get _animationDuration =>
      widget.itemAnimation == MyBottomNavigationBarAnimation.none
      ? Duration.zero
      : AppDurations.slow;

  Curve get _animationCurve =>
      widget.itemAnimation == MyBottomNavigationBarAnimation.bounce
      ? Curves.easeOutBack
      : Curves.easeOutQuint;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
      value: 1.0,
    );
    _controller.addListener(_onAnimationTick);
    _controller.addStatusListener(_onAnimationStatusChanged);
    _keys = List.generate(widget.items.length, (_) => GlobalKey());
    _itemStartValues = List.generate(
      widget.items.length,
      (i) => i == widget.currentIndex ? 1.0 : 0.0,
    );
    _itemCurrentValues = List<double>.from(_itemStartValues);
  }

  @override
  void dispose() {
    _controller.removeListener(_onAnimationTick);
    _controller.removeStatusListener(_onAnimationStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationTick() {
    final curvedT = _animationCurve.transform(_controller.value);
    for (int i = 0; i < _itemCurrentValues.length; i++) {
      final target = i == widget.currentIndex ? 1.0 : 0.0;
      _itemCurrentValues[i] = lerpDouble(_itemStartValues[i], target, curvedT)!;
    }
  }

  void _onAnimationStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _fromIndicatorRect = null;
      for (int i = 0; i < _itemCurrentValues.length; i++) {
        final target = i == widget.currentIndex ? 1.0 : 0.0;
        _itemStartValues[i] = target;
        _itemCurrentValues[i] = target;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentDirectionality = Directionality.of(context);
    final currentLocale = Localizations.maybeLocaleOf(context);
    final currentSize = MediaQuery.sizeOf(context);

    final bool isDirectionalityChanged =
        _lastDirectionality != null &&
        _lastDirectionality != currentDirectionality;
    final bool isLocaleChanged =
        _lastLocale != null && _lastLocale != currentLocale;
    final bool isSizeChanged = _lastSize != null && _lastSize != currentSize;

    _lastDirectionality = currentDirectionality;
    _lastLocale = currentLocale;
    _lastSize = currentSize;

    if (isDirectionalityChanged || isLocaleChanged || isSizeChanged) {
      _layoutVersion++;
      if (isDirectionalityChanged || isSizeChanged) {
        _fromIndicatorRect = null;
      }
    }
  }

  @override
  void didUpdateWidget(MyBottomNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemAnimation != widget.itemAnimation) {
      _controller.duration = _animationDuration;
    }

    final bool itemsCountChanged =
        oldWidget.items.length != widget.items.length;
    final bool layoutPropsChanged =
        oldWidget.expandItems != widget.expandItems ||
        oldWidget.displayMode != widget.displayMode ||
        oldWidget.itemOrientation != widget.itemOrientation ||
        oldWidget.itemHeight != widget.itemHeight ||
        oldWidget.padding != widget.padding;
    final bool selectionChanged = oldWidget.currentIndex != widget.currentIndex;

    bool itemsContentChanged = false;
    if (!itemsCountChanged) {
      for (int i = 0; i < widget.items.length; i++) {
        if (oldWidget.items[i].title != widget.items[i].title) {
          itemsContentChanged = true;
          break;
        }
      }
    }

    if (itemsCountChanged) {
      _keys = List.generate(widget.items.length, (_) => GlobalKey());
      _itemStartValues = List.generate(
        widget.items.length,
        (i) => i == widget.currentIndex ? 1.0 : 0.0,
      );
      _itemCurrentValues = List<double>.from(_itemStartValues);
      _fromIndicatorRect = null;
      _lastPaintedIndicatorRect = null;
      _controller.value = 1.0;
      _layoutVersion++;
      return;
    }

    if (layoutPropsChanged || itemsContentChanged) {
      _layoutVersion++;
      if (!_controller.isAnimating) {
        _fromIndicatorRect = null;
      }
    }

    if (selectionChanged) {
      if (widget.itemAnimation == MyBottomNavigationBarAnimation.none) {
        _fromIndicatorRect = null;
        for (int i = 0; i < _itemCurrentValues.length; i++) {
          final target = i == widget.currentIndex ? 1.0 : 0.0;
          _itemStartValues[i] = target;
          _itemCurrentValues[i] = target;
        }
        _controller.value = 1.0;
        _layoutVersion++;
      } else {
        // Snapshot mid-animation item values and indicator rect so rapid
        // tab switches continue smoothly from their current visual state.
        _itemStartValues = List<double>.from(_itemCurrentValues);
        _fromIndicatorRect = _lastPaintedIndicatorRect;
        _controller.forward(from: 0.0);
        _onAnimationTick();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final isSlidingMode =
        widget.itemAnimation == MyBottomNavigationBarAnimation.bounce ||
        widget.itemAnimation == MyBottomNavigationBarAnimation.slide;

    final activeColor = widget.selectedForegroundColor ?? colorScheme.primary;
    final inactiveColor =
        widget.unselectedForegroundColor ?? colorScheme.onSurfaceVariant;
    final activeIconSize =
        widget.selectedIconSize ??
        widget.unselectedIconSize ??
        context.iconL * 0.90;
    final inactiveIconSize = widget.unselectedIconSize ?? context.iconL * 0.90;
    final activeStyle =
        widget.selectedLabelStyle ??
        widget.unselectedLabelStyle ??
        textTheme.labelMedium!.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: context.setSize(11),
        );
    final inactiveStyle =
        widget.unselectedLabelStyle ??
        textTheme.labelMedium!.copyWith(fontSize: context.setSize(11));

    final defaultBgColor =
        widget.backgroundColor ??
        theme.bottomNavigationBarTheme.backgroundColor ??
        colorScheme.surface;
    final bgColor = defaultBgColor.withValues(
      alpha: widget.withBlur ? 0.8 : 1.0,
    );

    final borderRadius = widget.borderRadius ?? BorderRadius.zero;
    final hasShadow = (widget.elevation ?? context.elevationNone) > 0;
    final indicatorDecoration = BoxDecoration(
      color:
          widget.selectedBackgroundColor ??
          colorScheme.primary.withValues(alpha: 0.1),
      border: widget.itemBorder,
      borderRadius: widget.itemBorderRadius ?? context.brL,
    );
    final targetKey =
        widget.currentIndex >= 0 && widget.currentIndex < _keys.length
        ? _keys[widget.currentIndex]
        : null;

    Widget navContainer = Container(
      height: widget.height,
      constraints: widget.height != null
          ? null
          : BoxConstraints(
              minHeight: context.setSize(
                widget.itemOrientation ==
                        MyBottomNavigationBarItemOrientation.horizontal
                    ? 64.0
                    : 0.0,
              ),
            ),
      padding:
          widget.padding ??
          (widget.expandItems
              ? context.insetsAllXs
              : EdgeInsets.symmetric(
                  horizontal: context.spaceS,
                  vertical: context.spaceXs,
                )),
      decoration: BoxDecoration(
        color: bgColor,
        border: widget.border,
        borderRadius: borderRadius,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (isSlidingMode)
            Positioned.fill(
              child: CustomPaint(
                painter: _IndicatorPainter(
                  rowKey: _rowKey,
                  targetKey: targetKey,
                  animation: _controller,
                  curve: _animationCurve,
                  fromRect: _fromIndicatorRect,
                  decoration: indicatorDecoration,
                  layoutVersion: _layoutVersion,
                  onPaintRect: (rect) {
                    _lastPaintedIndicatorRect = rect;
                  },
                ),
              ),
            ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final children = <Widget>[];
              for (int i = 0; i < widget.items.length; i++) {
                if (widget.expandItems && i > 0) {
                  children.add(SizedBox(width: context.spaceXs));
                }
                final child = _BottomNavItem(
                  item: widget.items[i],
                  isSelected: widget.currentIndex == i,
                  animationValue: _itemCurrentValues[i],
                  onTap: () => widget.onItemSelected(i),
                  displayMode: widget.displayMode,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  activeIconSize: activeIconSize,
                  inactiveIconSize: inactiveIconSize,
                  activeStyle: activeStyle,
                  inactiveStyle: inactiveStyle,
                  selectedBackgroundColor: isSlidingMode
                      ? Colors.transparent
                      : (widget.selectedBackgroundColor ??
                            colorScheme.primary.withValues(alpha: 0.1)),
                  unselectedBackgroundColor:
                      widget.unselectedBackgroundColor ?? Colors.transparent,
                  itemBorder: isSlidingMode ? null : widget.itemBorder,
                  itemBorderRadius: widget.itemBorderRadius,
                  itemAnimation: widget.itemAnimation,
                  itemOrientation: widget.itemOrientation,
                  itemHeight: widget.itemHeight,
                );

                if (widget.expandItems) {
                  children.add(Expanded(key: _keys[i], child: child));
                } else {
                  children.add(KeyedSubtree(key: _keys[i], child: child));
                }
              }

              return Row(
                key: _rowKey,
                mainAxisAlignment: widget.expandItems
                    ? MainAxisAlignment.spaceEvenly
                    : (widget.items.length <= 1
                          ? MainAxisAlignment.center
                          : MainAxisAlignment.spaceBetween),
                children: children,
              );
            },
          ),
        ],
      ),
    );

    Widget content;
    if (widget.withBlur) {
      content = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: navContainer,
        ),
      );
    } else {
      content = navContainer;
    }

    if (hasShadow) {
      content = Container(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.1),
              blurRadius: widget.elevation ?? context.elevationNone,
              offset: Offset(0, context.setSize(4)),
            ),
          ],
        ),
        child: content,
      );
    }

    return SafeArea(
      child: Padding(padding: widget.margin ?? EdgeInsets.zero, child: content),
    );
  }
}

class _IndicatorPainter extends CustomPainter {
  final GlobalKey rowKey;
  final GlobalKey? targetKey;
  final Animation<double> animation;
  final Curve curve;
  final Rect? fromRect;
  final BoxDecoration decoration;
  final int layoutVersion;
  final ValueChanged<Rect> onPaintRect;

  _IndicatorPainter({
    required this.rowKey,
    required this.targetKey,
    required this.animation,
    required this.curve,
    required this.fromRect,
    required this.decoration,
    required this.layoutVersion,
    required this.onPaintRect,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final rowContext = rowKey.currentContext;
    final targetContext = targetKey?.currentContext;
    if (rowContext == null || targetContext == null) return;

    final rowBox = rowContext.findRenderObject() as RenderBox?;
    final targetBox = targetContext.findRenderObject() as RenderBox?;
    if (rowBox == null ||
        targetBox == null ||
        !rowBox.attached ||
        !targetBox.attached ||
        !rowBox.hasSize ||
        !targetBox.hasSize) {
      return;
    }

    final targetOffset = targetBox.localToGlobal(Offset.zero, ancestor: rowBox);
    final targetRect = targetOffset & targetBox.size;

    final Rect paintRect;
    final start = fromRect;
    if (start != null && animation.value < 1.0) {
      final curvedT = curve.transform(animation.value);
      final left = lerpDouble(start.left, targetRect.left, curvedT)!;
      final top = lerpDouble(start.top, targetRect.top, curvedT)!;
      final width = lerpDouble(
        start.width,
        targetRect.width,
        curvedT,
      )!.clamp(0.0, double.infinity);
      final height = lerpDouble(
        start.height,
        targetRect.height,
        curvedT,
      )!.clamp(0.0, double.infinity);
      paintRect = Rect.fromLTWH(left, top, width, height);
    } else {
      paintRect = targetRect;
    }

    onPaintRect(paintRect);

    final boxPainter = decoration.createBoxPainter();
    try {
      boxPainter.paint(
        canvas,
        paintRect.topLeft,
        ImageConfiguration(size: paintRect.size),
      );
    } finally {
      boxPainter.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _IndicatorPainter oldDelegate) {
    return oldDelegate.targetKey != targetKey ||
        oldDelegate.fromRect != fromRect ||
        oldDelegate.decoration != decoration ||
        oldDelegate.curve != curve ||
        oldDelegate.layoutVersion != layoutVersion ||
        oldDelegate.animation != animation;
  }
}

class _BottomNavItem extends StatelessWidget {
  final MyBottomNavigationBarItem item;
  final bool isSelected;
  final double animationValue;
  final VoidCallback onTap;
  final MyBottomNavigationBarDisplayMode displayMode;
  final Color activeColor;
  final Color inactiveColor;
  final double activeIconSize;
  final double inactiveIconSize;
  final TextStyle activeStyle;
  final TextStyle inactiveStyle;
  final Color selectedBackgroundColor;
  final Color unselectedBackgroundColor;
  final BoxBorder? itemBorder;
  final BorderRadiusGeometry? itemBorderRadius;
  final MyBottomNavigationBarAnimation itemAnimation;
  final MyBottomNavigationBarItemOrientation itemOrientation;
  final double? itemHeight;

  const _BottomNavItem({
    required this.item,
    required this.isSelected,
    required this.animationValue,
    required this.onTap,
    required this.displayMode,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeIconSize,
    required this.inactiveIconSize,
    required this.activeStyle,
    required this.inactiveStyle,
    required this.selectedBackgroundColor,
    required this.unselectedBackgroundColor,
    this.itemBorder,
    this.itemBorderRadius,
    required this.itemAnimation,
    required this.itemOrientation,
    this.itemHeight,
  });

  double _visibilityFactor({
    required bool visibleWhenSelected,
    required bool visibleWhenUnselected,
    required double t,
  }) {
    if (visibleWhenSelected == visibleWhenUnselected) {
      return visibleWhenSelected ? 1.0 : 0.0;
    }
    return visibleWhenSelected ? t : 1.0 - t;
  }

  Widget _buildAnimatedVisibility({
    required double factor,
    required bool isVertical,
    required AlignmentGeometry alignment,
    required Widget child,
  }) {
    if (factor >= 1.0) return child;
    return ClipRect(
      child: Align(
        alignment: alignment,
        widthFactor: isVertical ? 1.0 : factor,
        heightFactor: isVertical ? factor : 1.0,
        child: Opacity(opacity: factor, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = animationValue;
    final clampedT = t.clamp(0.0, 1.0);
    final color = Color.lerp(inactiveColor, activeColor, clampedT)!;
    final isAnimated = itemAnimation != MyBottomNavigationBarAnimation.none;
    final isScaleAnimation =
        itemAnimation == MyBottomNavigationBarAnimation.scale;
    final isVertical =
        itemOrientation == MyBottomNavigationBarItemOrientation.vertical;

    final iconFactor = _visibilityFactor(
      visibleWhenSelected: displayMode.shouldShowIcon(isSelected: true),
      visibleWhenUnselected: displayMode.shouldShowIcon(isSelected: false),
      t: clampedT,
    );
    final titleFactor = _visibilityFactor(
      visibleWhenSelected: displayMode.shouldShowTitle(isSelected: true),
      visibleWhenUnselected: displayMode.shouldShowTitle(isSelected: false),
      t: clampedT,
    );
    final gapFactor = (iconFactor * titleFactor).clamp(0.0, 1.0);

    final showBackground =
        selectedBackgroundColor != Colors.transparent ||
        unselectedBackgroundColor != Colors.transparent ||
        itemBorder != null;

    Widget? background;
    if (showBackground) {
      background = Container(
        decoration: BoxDecoration(
          color: Color.lerp(
            unselectedBackgroundColor,
            selectedBackgroundColor,
            clampedT,
          ),
          border: itemBorder,
          borderRadius: itemBorderRadius ?? context.brL,
        ),
      );

      if (isScaleAnimation) {
        background = Transform.scale(
          scale: lerpDouble(0.8, 1.0, clampedT)!,
          child: Opacity(opacity: clampedT, child: background),
        );
      }
    }

    return Tooltip(
      message: item.title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: itemBorderRadius is BorderRadius
              ? itemBorderRadius as BorderRadius
              : context.brL,
          splashColor: activeColor.withValues(alpha: 0.12),
          highlightColor: activeColor.withValues(alpha: 0.04),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (background != null) Positioned.fill(child: background),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      itemHeight ?? context.setSize(isVertical ? 48.0 : 56.0),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: context.spaceS,
                    horizontal: context.spaceM,
                  ),
                  child: Flex(
                    direction: isVertical ? Axis.vertical : Axis.horizontal,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (iconFactor > 0)
                        _buildAnimatedVisibility(
                          factor: iconFactor,
                          isVertical: isVertical,
                          alignment: isVertical
                              ? Alignment.bottomCenter
                              : AlignmentDirectional.center,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              gapFactor > 0 && isVertical && isAnimated
                                  ? lerpDouble(0, context.setSize(-3), t)! *
                                        gapFactor
                                  : 0,
                            ),
                            child: Transform.scale(
                              scale:
                                  itemAnimation ==
                                      MyBottomNavigationBarAnimation.bounce
                                  ? lerpDouble(1.0, 1.1, t)!
                                  : (isScaleAnimation
                                        ? lerpDouble(1.0, 1.15, clampedT)!
                                        : 1.0),
                              child: IconTheme(
                                data: IconThemeData(
                                  color: color,
                                  size: lerpDouble(
                                    inactiveIconSize,
                                    activeIconSize,
                                    clampedT,
                                  ),
                                ),
                                child: item.selectedIcon != null
                                    ? Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Opacity(
                                            opacity: (1.0 - t).clamp(0.0, 1.0),
                                            child: item.icon,
                                          ),
                                          Opacity(
                                            opacity: clampedT,
                                            child: item.selectedIcon!,
                                          ),
                                        ],
                                      )
                                    : item.icon,
                              ),
                            ),
                          ),
                        ),
                      if (gapFactor > 0)
                        SizedBox(
                          width: !isVertical ? context.spaceS * gapFactor : 0,
                          height: isVertical ? context.spaceXs * gapFactor : 0,
                        ),
                      if (titleFactor > 0)
                        _buildAnimatedVisibility(
                          factor: titleFactor,
                          isVertical: isVertical,
                          alignment: isVertical
                              ? Alignment.topCenter
                              : AlignmentDirectional.centerStart,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              gapFactor > 0 && isVertical && isAnimated
                                  ? lerpDouble(context.setSize(2), 0, t)! *
                                        gapFactor
                                  : 0,
                            ),
                            child: Transform.scale(
                              scale: isScaleAnimation
                                  ? lerpDouble(1.0, 1.15, clampedT)!
                                  : 1.0,
                              child: Text(
                                item.title,
                                style: TextStyle.lerp(
                                  inactiveStyle,
                                  activeStyle,
                                  clampedT,
                                )?.copyWith(color: color),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
