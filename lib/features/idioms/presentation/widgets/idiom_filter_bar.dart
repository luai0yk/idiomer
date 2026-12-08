import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_sort_option.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_metadata_l10n.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_sort_menu.dart';
import 'package:idiomer/shared/widgets/chips/animated_chip.dart';

/// Controls bar below the search bar showing the sort popup menu alongside a
/// horizontally scrollable row of small removable chips for active filters.
class IdiomFilterBar extends StatelessWidget {
  final IdiomSortOption sortOption;
  final IdiomType? selectedType;
  final IdiomRegion? selectedRegion;
  final String? selectedCategoryName;
  final bool enabled;
  final ValueChanged<IdiomSortOption> onSortSelected;
  final VoidCallback onClearType;
  final VoidCallback onClearRegion;
  final VoidCallback onClearCategory;

  const IdiomFilterBar({
    super.key,
    required this.sortOption,
    this.selectedType,
    this.selectedRegion,
    this.selectedCategoryName,
    this.enabled = true,
    required this.onSortSelected,
    required this.onClearType,
    required this.onClearRegion,
    required this.onClearCategory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasCategoryChip =
        selectedCategoryName != null && selectedCategoryName!.trim().isNotEmpty;
    final activeChips = <({String key, String label, VoidCallback onClear})>[
      if (selectedType != null)
        (
          key: 'type_${selectedType!.dbValue}',
          label: idiomTypeLabel(l10n, selectedType!),
          onClear: onClearType,
        ),
      if (selectedRegion != null)
        (
          key: 'region_${selectedRegion!.dbValue}',
          label: idiomRegionLabel(l10n, selectedRegion!),
          onClear: onClearRegion,
        ),
      if (hasCategoryChip)
        (
          key: 'category_$selectedCategoryName',
          label: selectedCategoryName!.trim(),
          onClear: onClearCategory,
        ),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.spaceM,
        0,
        context.spaceM,
        context.spaceXs,
      ),
      child: Row(
        children: [
          IdiomSortMenu(
            sortOption: sortOption,
            enabled: enabled,
            padding: EdgeInsets.zero,
            onSelected: onSortSelected,
          ),
          if (activeChips.isNotEmpty) ...[
            context.horizontalSpace(8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int i = 0; i < activeChips.length; i++) ...[
                      if (i > 0) context.horizontalSpace(6),
                      AnimatedChip(
                        key: ValueKey<String>(activeChips[i].key),
                        text: activeChips[i].label,
                        isSelected: true,
                        borderRadius: context.brCircular,
                        padding: EdgeInsets.symmetric(
                          horizontal: context.spaceS,
                          vertical: context.spaceXs,
                        ),
                        fontSize: context.setSize(11),
                        iconSize: context.iconXs,
                        suffixIcon: AppIcons.close,
                        onTap: () {
                          if (enabled) {
                            activeChips[i].onClear();
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
