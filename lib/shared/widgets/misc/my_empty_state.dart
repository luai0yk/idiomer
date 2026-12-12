import 'package:flutter/material.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

enum MyEmptyStateSize { normal, small }

class MyEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionText;
  final VoidCallback? onAction;
  final MyEmptyStateSize size;

  /// Keeps the icon, title, and subtitle at a consistent vertical center
  /// regardless of whether an action button is shown. Defaults to `true` for
  /// [MyEmptyStateSize.normal] and `false` for [MyEmptyStateSize.small].
  final bool? balanceActionSpace;

  const MyEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionText,
    this.onAction,
    this.size = MyEmptyStateSize.normal,
    this.balanceActionSpace,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final primary = colorScheme.primary;
    final isSmall = size == MyEmptyStateSize.small;
    final hasAction = actionText != null && onAction != null;
    final shouldBalanceAction = balanceActionSpace ?? !isSmall;
    final halfActionBase = (isSmall ? 43.0 : 52.0) * 0.5;

    final badgeSize = context.setSize(isSmall ? 64 : 82);
    final iconSize = context.setSize(isSmall ? 30 : 38);
    final badgeRadius = isSmall ? context.brL : context.brXl;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.setSize(isSmall ? 16 : 24),
        vertical: context.setSize(isSmall ? 16 : 24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (shouldBalanceAction && hasAction)
            context.verticalSpace(halfActionBase),
          Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  primary.withValues(alpha: 0.18),
                  primary.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: badgeRadius,
            ),
            child: Center(
              child: MyIcon(icon: icon, size: iconSize, color: primary),
            ),
          ),
          context.verticalSpace(isSmall ? 12 : 18),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (isSmall ? textTheme.titleSmall : textTheme.titleLarge)
                ?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  color: colorScheme.onSurface,
                ),
          ),
          context.verticalSpace(isSmall ? 4 : 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.screenWidth * 0.80),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: (isSmall ? textTheme.bodySmall : textTheme.bodyMedium)
                  ?.copyWith(height: 1.45, color: colorScheme.onSurfaceVariant),
            ),
          ),
          if (hasAction) ...[
            context.verticalSpace(isSmall ? 3 : 6),
            MyButton.text(
              text: actionText!,
              width: context.screenWidth * 0.5,
              height: context.setSize(isSmall ? 40 : 46),
              fontSize: context.setSize(isSmall ? 13 : 14),
              padding: EdgeInsets.symmetric(horizontal: context.spaceL),
              borderRadius: context.brL,
              onPressed: onAction,
            ),
          ] else if (shouldBalanceAction)
            context.verticalSpace(halfActionBase),
        ],
      ),
    );
  }
}
