import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/cards/my_section_card.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';

class SettingsAboutSection extends StatelessWidget {
  const SettingsAboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final extendedColors = context.extendedColors;

    return MySectionCard(
      title: l10n.about,
      color: Colors.transparent,
      children: [
        MyCard.filled(
          borderRadius: context.brXl,
          padding: EdgeInsets.zero,
          child: MyListTile(
            leading: IconBadge(
              icon: AppIcons.info,
              color: extendedColors.info.color,
            ),
            borderRadius: context.brXl,
            title: l10n.aboutIdiomer,
            subtitle: l10n.aboutIdiomerSubtitle,
            trailingIcon: AppIcons.arrowForward(context),
            onTap: () => context.push(AppRoutes.about),
          ),
        ),
      ],
    );
  }
}
