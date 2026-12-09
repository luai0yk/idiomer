import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_assets.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/images/my_image.dart';

/// Airy editorial brand header for [DbSetupPage].
class DbSetupHeroCard extends StatelessWidget {
  const DbSetupHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MyImage.asset(
          asset: AppAssets.appIconDark,
          color: colorScheme.primary,
          width: context.setSize(184),
          height: context.setSize(54),
          fit: BoxFit.cover,
        ),
        context.verticalSpace(12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.setSize(300)),
          child: Text(
            l10n.dbSetupSubtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
