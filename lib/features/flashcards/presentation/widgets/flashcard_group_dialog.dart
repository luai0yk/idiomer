import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/dialog_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/flashcards/data/datasources/flashcards_local_datasource.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_metadata_l10n.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_filter_sheet.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/tiles/my_checkbox_tile.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';

typedef CreateFlashcardGroupCallback =
    Future<void> Function(
      String name, {
      bool fillWithIdioms,
      int? categoryId,
      IdiomType? type,
      IdiomRegion? region,
    });

/// Reusable dialog for creating or renaming a flashcard group.
class FlashcardGroupDialog extends StatefulWidget {
  final String title;
  final String submitLabel;
  final IconData statusIcon;
  final String? initialName;
  final bool showFillOptions;
  final List<CategoryEntity> categories;
  final CreateFlashcardGroupCallback onSubmit;

  const FlashcardGroupDialog({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    this.statusIcon = AppIcons.flashcards,
    this.initialName,
    this.showFillOptions = false,
    this.categories = const [],
  });

  static Future<void> showCreate({
    required BuildContext context,
    List<CategoryEntity> categories = const [],
    required CreateFlashcardGroupCallback onCreate,
  }) {
    final l10n = context.l10n;
    return DialogHelper.show(
      child: FlashcardGroupDialog(
        title: l10n.createGroup,
        submitLabel: l10n.create,
        statusIcon: AppIcons.flashcards,
        showFillOptions: true,
        categories: categories,
        onSubmit: onCreate,
      ),
    );
  }

  static Future<void> showRename({
    required BuildContext context,
    required String currentName,
    required Future<void> Function(String name) onRename,
  }) {
    final l10n = context.l10n;
    return DialogHelper.show(
      child: FlashcardGroupDialog(
        title: l10n.renameGroup,
        submitLabel: l10n.save,
        statusIcon: AppIcons.edit,
        initialName: currentName,
        onSubmit: (name, {fillWithIdioms = false, categoryId, type, region}) =>
            onRename(name),
      ),
    );
  }

  @override
  State<FlashcardGroupDialog> createState() => _FlashcardGroupDialogState();
}

class _FlashcardGroupDialogState extends State<FlashcardGroupDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _fillWithIdioms = false;
  int? _selectedCategoryId;
  IdiomType? _selectedType;
  IdiomRegion? _selectedRegion;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    try {
      await widget.onSubmit(
        _controller.text.trim(),
        fillWithIdioms: widget.showFillOptions && _fillWithIdioms,
        categoryId: _fillWithIdioms ? _selectedCategoryId : null,
        type: _fillWithIdioms ? _selectedType : null,
        region: _fillWithIdioms ? _selectedRegion : null,
      );
      if (mounted) {
        DialogHelper.dismiss();
      }
    } on DuplicateFlashcardGroupException {
      ToastHelper.show(
        msg: l10n.groupAlreadyExists,
        status: ToastStatus.warning,
      );
    } catch (_) {
      ToastHelper.show(msg: l10n.loadErrorTitle, status: ToastStatus.danger);
    }
  }

  void _openFilterPicker() {
    FocusScope.of(context).unfocus();
    IdiomFilterSheet.show(
      context,
      categories: widget.categories,
      selectedCategoryId: _selectedCategoryId,
      includeAllOption: true,
      showTypeFilter: true,
      selectedType: _selectedType,
      showRegionFilter: true,
      selectedRegion: _selectedRegion,
      onApply: (categoryId, type, region) {
        if (!mounted) return;
        setState(() {
          _selectedCategoryId = categoryId;
          _selectedType = type;
          _selectedRegion = region;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final selectedCategory = _selectedCategoryId == null
        ? null
        : widget.categories
              .where((c) => c.id == _selectedCategoryId)
              .firstOrNull;
    final selectedFilterLabel =
        idiomFilterSummaryLabel(
          l10n,
          type: _selectedType,
          region: _selectedRegion,
          categoryName: selectedCategory?.localizedName(isArabic: isArabic),
        ) ??
        l10n.allCategories;

    return MyDialog(
      title: widget.title,
      statusIcon: widget.statusIcon,
      buttonsCanPopAutomatically: false,
      customContent: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.spaceXl,
            context.spaceM,
            context.spaceXl,
            context.spaceS,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MyTextField(
                controller: _controller,
                autofocus: true,
                isRequired: true,
                maxLength: AppConstants.maxNameLength,
                labelText: l10n.groupName,
                hintText: l10n.groupNameHint,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _handleSubmit(),
              ),
              if (widget.showFillOptions) ...[
                context.verticalSpace(12),
                MyCard.filled(
                  color: colorScheme.surfaceContainer,
                  borderRadius: context.brL,
                  padding: EdgeInsets.zero,
                  child: MyCheckboxTile(
                    title: l10n.fillGroupWithIdioms(
                      AppConstants.quizQuestionCount,
                    ),
                    subtitle: l10n.fillGroupWithIdiomsSubtitle,
                    value: _fillWithIdioms,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (value) {
                      FocusScope.of(context).unfocus();
                      setState(() => _fillWithIdioms = value);
                    },
                  ),
                ),
                AnimatedSize(
                  duration: AppDurations.fast,
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _fillWithIdioms
                      ? Padding(
                          padding: EdgeInsets.only(top: context.spaceS),
                          child: MyCard.bordered(
                            color: colorScheme.surfaceContainer,
                            borderColor: colorScheme.outlineVariant,
                            borderRadius: context.brL,
                            padding: EdgeInsets.zero,
                            child: MyListTile(
                              leadingIcon: AppIcons.filter,
                              title: l10n.reminderCategoryTitle,
                              subtitle: selectedFilterLabel,
                              subtitleColor: colorScheme.primary,
                              trailingIcon: AppIcons.arrowForward(context),
                              borderRadius: context.brL,
                              onTap: _openFilterPicker,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ),
      primaryButton: DialogButton(
        text: widget.submitLabel,
        onPressed: _handleSubmit,
      ),
      secondaryButton: DialogButton(
        text: l10n.cancel,
        onPressed: DialogHelper.dismiss,
      ),
    );
  }
}
