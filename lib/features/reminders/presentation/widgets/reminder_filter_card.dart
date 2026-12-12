import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/content_metadata_l10n.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';

class ReminderFilterCard extends StatelessWidget {
  final CategoryEntity? selectedCategory;
  final ContentType? selectedType;
  final ContentRegion? selectedRegion;
  final bool enabled;
  final VoidCallback onTap;

  const ReminderFilterCard({
    super.key,
    required this.selectedCategory,
    this.selectedType,
    this.selectedRegion,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final filterSummary = contentFilterSummaryLabel(
      l10n,
      type: selectedType,
      region: selectedRegion,
      categoryName: selectedCategory?.localizedName(isArabic: isArabic),
    );
    final hasAnyFilter = filterSummary != null;

    return MyCard.filled(
      color: colorScheme.surfaceContainer,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: MyListTile(
        leading: IconBadge(icon: AppIcons.filter, color: colorScheme.primary),
        borderRadius: context.brXl,
        title: l10n.filters,
        subtitle: filterSummary ?? l10n.all,
        subtitleColor: hasAnyFilter
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant,
        trailingIcon: AppIcons.arrowForward(context),
        enabled: enabled,
        onTap: enabled ? onTap : null,
      ),
    );
  }
}
