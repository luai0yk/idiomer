import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/features/idioms/domain/entities/category_entity.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_region.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_type.dart';
import 'package:idiomer/features/idioms/presentation/utils/idiom_metadata_l10n.dart';
import 'package:idiomer/features/idioms/presentation/widgets/idiom_filter_sheet.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';

/// Helper for picking custom quiz idiom sections and launching [QuizSessionPage].
class QuizSectionPickerHelper {
  QuizSectionPickerHelper._();

  static String? buildSectionSummaryLabel(
    AppLocalizations l10n, {
    required List<CategoryEntity> categories,
    int? categoryId,
    IdiomType? type,
    IdiomRegion? region,
    required bool isArabic,
  }) {
    final category = categoryId == null
        ? null
        : categories.where((c) => c.id == categoryId).firstOrNull;
    return idiomFilterSummaryLabel(
      l10n,
      type: type,
      region: region,
      categoryName: category?.localizedName(isArabic: isArabic),
    );
  }

  static Future<void> pickAndLaunchQuiz(
    BuildContext context, {
    required List<CategoryEntity> categories,
  }) {
    final l10n = context.l10n;
    return IdiomFilterSheet.show(
      context,
      title: l10n.chooseQuizSections,
      confirmButtonText: l10n.startQuiz,
      categories: categories,
      selectedCategoryId: null,
      includeAllOption: true,
      showTypeFilter: true,
      selectedType: null,
      showRegionFilter: true,
      selectedRegion: null,
      onApply: (categoryId, type, region) {
        if (!context.mounted) return;
        launchQuiz(
          context,
          categories: categories,
          categoryId: categoryId,
          type: type,
          region: region,
        );
      },
    );
  }

  static void launchQuiz(
    BuildContext context, {
    required List<CategoryEntity> categories,
    int? categoryId,
    IdiomType? type,
    IdiomRegion? region,
  }) {
    final l10n = context.l10n;
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    final title = buildSectionSummaryLabel(
      l10n,
      categories: categories,
      categoryId: categoryId,
      type: type,
      region: region,
      isArabic: isArabic,
    );
    context.push(
      AppRoutes.quizSession,
      extra: QuizSessionArgs(
        categoryId: categoryId,
        type: type,
        region: region,
        title: title,
      ),
    );
  }
}
