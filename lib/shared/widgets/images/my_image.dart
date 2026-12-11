import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

class MyImage extends StatelessWidget {
  final String assetImage;
  final Color? color;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? borderColor;
  final double? borderWidth;
  final EdgeInsets? padding;
  final Color? backgroundColor;

  const MyImage.asset({
    super.key,
    required String asset,
    this.borderRadius,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.color,
    this.borderColor,
    this.borderWidth,
    this.padding,
    this.backgroundColor,
  }) : assetImage = asset;

  @override
  Widget build(BuildContext context) {
    Widget content = Image.asset(
      assetImage,
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      color: color,
      errorBuilder: _buildErrorIcon,
    );

    final resolvedRadius = borderRadius ?? context.brM;

    if (padding != null && padding != EdgeInsets.zero) {
      final innerRadius = BorderRadius.only(
        topLeft: resolvedRadius.topLeft / 1.5,
        topRight: resolvedRadius.topRight / 1.5,
        bottomLeft: resolvedRadius.bottomLeft / 1.5,
        bottomRight: resolvedRadius.bottomRight / 1.5,
      );
      content = ClipRRect(borderRadius: innerRadius, child: content);
    }

    return MyCard.filled(
      width: width,
      height: height,
      padding: padding ?? EdgeInsets.zero,
      borderRadius: resolvedRadius,
      color: backgroundColor ?? Colors.transparent,
      borderColor: borderColor,
      borderWidth: borderWidth,
      child: content,
    );
  }

  Widget _buildErrorIcon(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double iconSize = context.setSize(35);
        if (constraints.maxWidth != double.infinity &&
            constraints.maxHeight != double.infinity) {
          final minSize = constraints.maxWidth < constraints.maxHeight
              ? constraints.maxWidth
              : constraints.maxHeight;
          if (minSize > 0) {
            iconSize = (minSize * 0.4).clamp(16.0, context.setSize(35));
          }
        }
        return Container(
          color: context.colorScheme.surfaceContainer,
          alignment: Alignment.center,
          child: MyIcon(
            icon: AppIcons.imageNotSupported,
            size: iconSize,
            color: context.colorScheme.onSurfaceVariant,
          ),
        );
      },
    );
  }
}
