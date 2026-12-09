import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/bottom_sheet_helper.dart';
import 'package:idiomer/features/content/domain/entities/category_entity.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/lists/selectable_list.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';

/// Bottom sheet allowing the user to pick one of an entry's categories
/// when adding it to flashcards.
class FlashcardCategoryPickerSheet extends StatelessWidget {
  final String title;
  final List<CategoryEntity> categories;
  final List<FlashcardGroupEntity> existingGroups;
  final Future<void> Function(CategoryEntity category) onCategorySelected;

  const FlashcardCategoryPickerSheet({
    super.key,
    required this.title,
    required this.categories,
    this.existingGroups = const [],
    required this.onCategorySelected,
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required List<CategoryEntity> categories,
    List<FlashcardGroupEntity> existingGroups = const [],
    required Future<void> Function(CategoryEntity category) onCategorySelected,
  }) {
    return BottomSheetHelper.show<void>(
      child: FlashcardCategoryPickerSheet(
        title: title,
        categories: categories,
        existingGroups: existingGroups,
        onCategorySelected: onCategorySelected,
      ),
    );
  }

  FlashcardGroupEntity? _findExistingGroup(
    CategoryEntity category,
    bool isArabic,
  ) {
    for (final group in existingGroups) {
      if (group.categoryId == category.id) return group;
    }
    final localizedName = category
        .localizedName(isArabic: isArabic)
        .trim()
        .toLowerCase();
    for (final group in existingGroups) {
      if (group.name.trim().toLowerCase() == localizedName) return group;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final enableSearch = categories.length > 6;

    return MyBottomSheet(
      title: title,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SelectableList<CategoryEntity>.single(
              items: categories,
              enableSearch: enableSearch,
              searchFilter: (category, query) =>
                  category.englishName.toLowerCase().contains(query) ||
                  category.arabicName.toLowerCase().contains(query),
              separatorHeight: context.spaceS,
              padding: enableSearch
                  ? null
                  : EdgeInsets.fromLTRB(
                      context.spaceM,
                      context.spaceXs,
                      context.spaceM,
                      context.spaceM,
                    ),
              itemLabel: (category) =>
                  category.localizedName(isArabic: isArabic),
              itemBuilder: (context, category, isSelected, onTap) {
                final existingGroup = _findExistingGroup(category, isArabic);
                final subtitle = existingGroup != null
                    ? l10n.flashcardsCount(existingGroup.contentCount)
                    : l10n.newGroup;
                return _CategoryOptionCard(
                  title: category.localizedName(isArabic: isArabic),
                  subtitle: subtitle,
                  textTheme: textTheme,
                  colorScheme: colorScheme,
                  onTap: onTap,
                );
              },
              onChanged: (category) async {
                BottomSheetHelper.dismiss();
                await onCategorySelected(category);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextTheme textTheme;
  final ColorScheme colorScheme;
  final VoidCallback onTap;

  const _CategoryOptionCard({
    required this.title,
    required this.subtitle,
    required this.textTheme,
    required this.colorScheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = colorScheme.primary;

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: context.setSize(44),
            height: context.setSize(44),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.12),
              borderRadius: context.brL,
            ),
            child: Center(
              child: MyIcon(
                icon: AppIcons.category,
                color: primary,
                size: context.iconM,
              ),
            ),
          ),
          context.horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                context.verticalSpace(4),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
