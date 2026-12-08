import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/bottom_sheet_helper.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_metadata_l10n.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/chips/animated_chip.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';

typedef IdiomFilterApplyCallback =
    void Function(int? categoryId, IdiomType? type, IdiomRegion? region);

/// Bottom sheet for picking Type, Region, and Category filters.
/// Changes stay local until the user taps the Apply button.
class IdiomFilterSheet extends StatefulWidget {
  final List<CategoryEntity> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?>? onCategorySelected;
  final bool includeAllOption;
  final bool showTypeFilter;
  final IdiomType? selectedType;
  final ValueChanged<IdiomType?>? onTypeSelected;
  final bool showRegionFilter;
  final IdiomRegion? selectedRegion;
  final ValueChanged<IdiomRegion?>? onRegionSelected;
  final VoidCallback? onClearFilters;
  final IdiomFilterApplyCallback? onApply;
  final String? confirmButtonText;
  final VoidCallback? onConfirm;

  const IdiomFilterSheet({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    this.onCategorySelected,
    this.includeAllOption = true,
    this.showTypeFilter = false,
    this.selectedType,
    this.onTypeSelected,
    this.showRegionFilter = false,
    this.selectedRegion,
    this.onRegionSelected,
    this.onClearFilters,
    this.onApply,
    this.confirmButtonText,
    this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required List<CategoryEntity> categories,
    required int? selectedCategoryId,
    ValueChanged<int?>? onCategorySelected,
    bool includeAllOption = true,
    bool showTypeFilter = false,
    IdiomType? selectedType,
    ValueChanged<IdiomType?>? onTypeSelected,
    bool showRegionFilter = false,
    IdiomRegion? selectedRegion,
    ValueChanged<IdiomRegion?>? onRegionSelected,
    VoidCallback? onClearFilters,
    IdiomFilterApplyCallback? onApply,
    String? confirmButtonText,
    VoidCallback? onConfirm,
    String? title,
  }) {
    final l10n = context.l10n;
    final isFilterMode = showTypeFilter || showRegionFilter;
    return BottomSheetHelper.show<void>(
      child: MyBottomSheet(
        title:
            title ?? (isFilterMode ? l10n.filterIdioms : l10n.selectCategory),
        padding: EdgeInsets.zero,
        child: IdiomFilterSheet(
          categories: categories,
          selectedCategoryId: selectedCategoryId,
          onCategorySelected: onCategorySelected,
          includeAllOption: includeAllOption,
          showTypeFilter: showTypeFilter,
          selectedType: selectedType,
          onTypeSelected: onTypeSelected,
          showRegionFilter: showRegionFilter,
          selectedRegion: selectedRegion,
          onRegionSelected: onRegionSelected,
          onClearFilters: onClearFilters,
          onApply: onApply,
          confirmButtonText: confirmButtonText,
          onConfirm: onConfirm,
        ),
      ),
    );
  }

  @override
  State<IdiomFilterSheet> createState() => _IdiomFilterSheetState();
}

class _IdiomFilterSheetState extends State<IdiomFilterSheet> {
  late int? _selectedCategoryId;
  late IdiomType? _selectedType;
  late IdiomRegion? _selectedRegion;

  bool get _isFilterMode => widget.showTypeFilter || widget.showRegionFilter;

  bool get _hasAnySelection =>
      _selectedCategoryId != null ||
      _selectedType != null ||
      _selectedRegion != null;

  @override
  void initState() {
    super.initState();
    _selectedCategoryId = widget.selectedCategoryId;
    _selectedType = widget.selectedType;
    _selectedRegion = widget.selectedRegion;
  }

  void _selectType(IdiomType? type) {
    setState(() => _selectedType = type);
  }

  void _selectRegion(IdiomRegion? region) {
    setState(() => _selectedRegion = region);
  }

  void _selectCategory(int? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
  }

  void _clearAll() {
    // Keep clear local as well; filters commit only when Apply is tapped.
    setState(() {
      _selectedType = null;
      _selectedRegion = null;
      _selectedCategoryId = null;
    });
  }

  void _applyAndClose() {
    BottomSheetHelper.dismiss();
    if (widget.onApply != null) {
      widget.onApply!(_selectedCategoryId, _selectedType, _selectedRegion);
    } else {
      widget.onCategorySelected?.call(_selectedCategoryId);
      widget.onTypeSelected?.call(_selectedType);
      widget.onRegionSelected?.call(_selectedRegion);
    }
    widget.onConfirm?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final isArabic = Directionality.of(context) == TextDirection.rtl;

    final categoryItems = <CategoryEntity?>[
      if (widget.includeAllOption) null,
      ...widget.categories,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.spaceM,
              context.spaceS,
              context.spaceM,
              context.spaceS,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.showTypeFilter) ...[
                  _buildSectionHeader(
                    l10n.filterByType,
                    textTheme,
                    colorScheme,
                  ),
                  context.verticalSpace(8),
                  _buildTypeWrap(context, l10n),
                  context.verticalSpace(24),
                ],
                if (widget.showRegionFilter) ...[
                  _buildSectionHeader(
                    l10n.filterByRegion,
                    textTheme,
                    colorScheme,
                  ),
                  context.verticalSpace(8),
                  _buildRegionWrap(context, l10n),
                  context.verticalSpace(24),
                ],
                if (_isFilterMode) ...[
                  _buildSectionHeader(
                    l10n.categoriesLabel,
                    textTheme,
                    colorScheme,
                  ),
                  context.verticalSpace(8),
                ],
                _buildCategoriesWrap(
                  context,
                  l10n,
                  categoryItems,
                  isArabic: isArabic,
                ),
              ],
            ),
          ),
        ),
        context.verticalSpace(30),
        _buildFooter(context, l10n),
      ],
    );
  }

  Widget _buildSectionHeader(
    String title,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Text(
      title,
      style: textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
    );
  }

  Widget _buildTypeWrap(BuildContext context, AppLocalizations l10n) {
    return Wrap(
      spacing: context.spaceS,
      runSpacing: context.spaceS,
      children: [
        AnimatedChip(
          text: l10n.idiomTypeAll,
          isSelected: _selectedType == null,
          onTap: () => _selectType(null),
        ),
        for (final type in IdiomType.values)
          AnimatedChip(
            text: idiomTypeLabel(l10n, type),
            isSelected: _selectedType == type,
            onTap: () => _selectType(_selectedType == type ? null : type),
          ),
      ],
    );
  }

  Widget _buildRegionWrap(BuildContext context, AppLocalizations l10n) {
    return Wrap(
      spacing: context.spaceS,
      runSpacing: context.spaceS,
      children: [
        AnimatedChip(
          text: l10n.idiomRegionAll,
          isSelected: _selectedRegion == null,
          onTap: () => _selectRegion(null),
        ),
        for (final region in const [
          IdiomRegion.us,
          IdiomRegion.uk,
          IdiomRegion.both,
        ])
          AnimatedChip(
            text: idiomRegionLabel(l10n, region),
            isSelected: _selectedRegion == region,
            onTap: () =>
                _selectRegion(_selectedRegion == region ? null : region),
          ),
      ],
    );
  }

  Widget _buildCategoriesWrap(
    BuildContext context,
    AppLocalizations l10n,
    List<CategoryEntity?> categories, {
    required bool isArabic,
  }) {
    return Wrap(
      spacing: context.spaceS,
      runSpacing: context.spaceS,
      children: [
        for (final category in categories)
          AnimatedChip(
            text: category == null
                ? l10n.allCategories
                : category.localizedName(isArabic: isArabic),
            isSelected: _selectedCategoryId == category?.id,
            onTap: () => _selectCategory(category?.id),
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations l10n) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: context.insetsAllM,
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: MyButton.outlinedNeutral(
                text: l10n.clear,
                isDisabled: !_hasAnySelection,
                padding: EdgeInsets.symmetric(horizontal: context.spaceM),
                onPressed: _clearAll,
              ),
            ),
            SizedBox(width: context.spaceM),
            Expanded(
              flex: 2,
              child: MyButton.primary(
                text: widget.confirmButtonText ?? l10n.apply,
                onPressed: _applyAndClose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
