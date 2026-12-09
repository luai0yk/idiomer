import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/snackbar_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_cubit.dart';
import 'package:idiomer/features/content/presentation/cubit/content_detail_state.dart';
import 'package:idiomer/features/content/presentation/widgets/content_detail_header.dart';
import 'package:idiomer/features/content/presentation/widgets/content_detail_hero_card.dart';
import 'package:idiomer/features/content/presentation/widgets/content_detail_sections.dart';
import 'package:idiomer/features/content/presentation/widgets/content_detail_variants_section.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_category_picker_sheet.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_group_picker_sheet.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/buttons/my_favorite_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/content/content_share_sheet.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/misc/my_snackbar.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

class ContentDetailPage extends StatefulWidget {
  final int contentId;

  const ContentDetailPage({super.key, required this.contentId});

  @override
  State<ContentDetailPage> createState() => _ContentDetailPageState();
}

class _ContentDetailPageState extends State<ContentDetailPage> {
  TtsService? _ttsService;

  @override
  void initState() {
    super.initState();
    _ttsService = sl.isRegistered<TtsService>() ? sl<TtsService>() : null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ContentDetailCubit>().watchContent(widget.contentId);
      }
    });
  }

  @override
  void dispose() {
    final tts = _ttsService;
    if (tts != null && tts.activeUtteranceId.value != null) {
      Future.microtask(tts.stop);
    }
    super.dispose();
  }

  Future<void> _speakText(String text, {required String utteranceId}) async {
    final tts = _ttsService;
    if (tts == null) return;
    final config = SettingsHelper.readTtsConfig(context);
    await tts.speak(
      text,
      utteranceId: utteranceId,
      accent: config.accent,
      speechRate: config.speechRate,
      voiceName: config.voiceName,
      voiceLocale: config.voiceLocale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return BlocBuilder<ContentDetailCubit, ContentDetailState>(
      builder: (context, state) {
        final content = state.content;

        return Scaffold(
          backgroundColor: colorScheme.surface,
          body: ScrollUnderHeaderColumn(
            headerBuilder: (context, showBottomBorder) => ContentDetailHeader(
              title: l10n.details,
              showBottomBorder: showBottomBorder,
              actions: content == null
                  ? const []
                  : [
                      MyFavoriteButton(
                        initialIsFavorite: content.isFavorite,
                        iconColor: colorScheme.primary,
                        onChanged: (_) =>
                            context.read<ContentDetailCubit>().toggleFavorite(),
                      ),
                      MyIconButton.ghost(
                        icon: state.isInFlashcards
                            ? AppIcons.flashcardsFilled
                            : AppIcons.flashcards,
                        iconColor: colorScheme.primary,
                        tooltip: l10n.addToFlashcards,
                        autoLoading: false,
                        onPressed: () => _handleFlashcardAction(
                          context,
                          state,
                          content,
                          l10n,
                        ),
                      ),
                      MyIconButton.ghost(
                        icon: AppIcons.share,
                        autoLoading: false,
                        iconColor: colorScheme.primary,
                        tooltip: l10n.share,
                        onPressed: () => ContentShareSheet.show(
                          context: context,
                          content: content,
                        ),
                      ),
                    ],
            ),
            body: _buildBody(context, state, l10n),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ContentDetailState state,
    AppLocalizations l10n,
  ) {
    if (state.status == ContentDetailStatus.initial ||
        state.status == ContentDetailStatus.loading) {
      return Center(child: MyLoadingState(label: l10n.loadingDetails));
    }

    if (state.status == ContentDetailStatus.error) {
      return Center(
        child: MyEmptyState(
          icon: AppIcons.error,
          title: l10n.somethingWentWrong,
          subtitle: l10n.loadErrorSubtitle,
          actionText: l10n.retry,
          onAction: () => context.read<ContentDetailCubit>().retry(),
        ),
      );
    }

    final content = state.content;
    if (state.status == ContentDetailStatus.notFound || content == null) {
      return Center(
        child: MyEmptyState(
          icon: AppIcons.content,
          title: l10n.entryNotFound,
          subtitle: l10n.entryNotFoundSubtitle,
        ),
      );
    }

    final showTranslation = SettingsHelper.watchShowTranslation(context);

    Widget buildContent(String? activeUtteranceId) {
      final heroUtteranceId = 'content_${content.id}';
      return SelectionArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            context.spaceM,
            context.spaceM,
            context.spaceM,
            context.spaceXxl,
          ),
          children: [
            ContentDetailHeroCard(
              content: content,
              isSpeaking: activeUtteranceId == heroUtteranceId,
              onSpeak: _ttsService == null
                  ? null
                  : () => _speakText(
                      content.englishText,
                      utteranceId: heroUtteranceId,
                    ),
              onCopy: () => _copyText(
                showTranslation && content.arabicText.trim().isNotEmpty
                    ? '${content.englishText}\n${content.arabicText}'
                    : content.englishText,
                l10n.copiedToClipboard,
              ),
            ),
            if (content.variants.isNotEmpty) ...[
              context.verticalSpace(20),
              ContentDetailSectionTitle(
                title: l10n.alsoPhrasedAs,
                icon: AppIcons.content,
              ),
              context.verticalSpace(8),
              ContentDetailVariantsSection(
                variants: content.variants,
                activeUtteranceId: activeUtteranceId,
                onVariantTap: (variant) {
                  if (_ttsService != null) {
                    _speakText(
                      variant.variantText,
                      utteranceId: 'var_${variant.id}',
                    );
                  } else {
                    _copyText(variant.variantText, l10n.copiedToClipboard);
                  }
                },
              ),
            ],
            if (content.definitions.isNotEmpty) ...[
              context.verticalSpace(20),
              ContentDetailSectionTitle(
                title: content.definitions.length > 1
                    ? l10n.meanings
                    : l10n.meaning,
                icon: AppIcons.info,
              ),
              context.verticalSpace(8),
              for (int i = 0; i < content.definitions.length; i++) ...[
                if (i > 0) context.verticalSpace(8),
                ContentDetailDefinitionCard(
                  definition: content.definitions[i],
                  showIndex: content.definitions.length > 1,
                  index: i + 1,
                  showTranslation: showTranslation,
                  activeUtteranceId: activeUtteranceId,
                  onSpeak: _ttsService == null
                      ? null
                      : (text, id) => _speakText(text, utteranceId: id),
                  onCopy: (text) => _copyText(text, l10n.copiedToClipboard),
                ),
              ],
            ],
            if (content.examples.isNotEmpty) ...[
              context.verticalSpace(20),
              ContentDetailSectionTitle(
                title: content.examples.length > 1
                    ? l10n.examples
                    : l10n.example,
                icon: AppIcons.text,
              ),
              context.verticalSpace(8),
              for (int i = 0; i < content.examples.length; i++) ...[
                if (i > 0) context.verticalSpace(8),
                ContentDetailExampleCard(
                  example: content.examples[i],
                  showIndex: content.examples.length > 1,
                  index: i + 1,
                  showTranslation: showTranslation,
                  activeUtteranceId: activeUtteranceId,
                  onSpeak: _ttsService == null
                      ? null
                      : (text, id) => _speakText(text, utteranceId: id),
                  onCopy: (text) => _copyText(text, l10n.copiedToClipboard),
                ),
              ],
            ],
            if (ContentDetailNotesCard.hasNotes(
              content,
              showTranslation: showTranslation,
            )) ...[
              context.verticalSpace(20),
              ContentDetailSectionTitle(
                title: l10n.notes,
                icon: AppIcons.notes,
              ),
              context.verticalSpace(8),
              ContentDetailNotesCard(
                content: content,
                showTranslation: showTranslation,
              ),
            ],
          ],
        ),
      );
    }

    if (_ttsService == null) {
      return buildContent(null);
    }

    return ValueListenableBuilder<String?>(
      valueListenable: _ttsService!.activeUtteranceId,
      builder: (context, activeId, _) => buildContent(activeId),
    );
  }

  Future<void> _copyText(String text, String toastMessage) async {
    await Clipboard.setData(ClipboardData(text: text));
    ToastHelper.show(msg: toastMessage, status: ToastStatus.success);
  }

  Future<void> _handleFlashcardAction(
    BuildContext context,
    ContentDetailState state,
    ContentDetailEntity content,
    AppLocalizations l10n,
  ) async {
    final cubit = context.read<ContentDetailCubit>();
    if (state.flashcardGroups.isNotEmpty) {
      await _showChangeGroupSheet(
        context,
        cubit: cubit,
        currentGroup: state.flashcardGroups.first,
        l10n: l10n,
      );
      return;
    }

    final isArabic = Directionality.of(context) == TextDirection.rtl;
    if (content.categories.length > 1) {
      await FlashcardCategoryPickerSheet.show(
        context: context,
        title: l10n.selectCategory,
        categories: content.categories,
        existingGroups: state.allFlashcardGroups,
        onCategorySelected: (category) => _saveToCategoryGroup(
          context,
          cubit: cubit,
          groupName: category.localizedName(isArabic: isArabic),
          categoryId: category.id,
          l10n: l10n,
        ),
      );
      return;
    }

    final firstCategory = content.categories.firstOrNull;
    await _saveToCategoryGroup(
      context,
      cubit: cubit,
      groupName:
          firstCategory?.localizedName(isArabic: isArabic) ?? l10n.general,
      categoryId: firstCategory?.id,
      l10n: l10n,
    );
  }

  Future<void> _saveToCategoryGroup(
    BuildContext context, {
    required ContentDetailCubit cubit,
    required String groupName,
    required int? categoryId,
    required AppLocalizations l10n,
  }) async {
    final result = await cubit.saveToDefaultFlashcardGroup(
      groupName: groupName,
      categoryId: categoryId,
    );
    if (result == null || !context.mounted) return;

    SnackBarHelper.show(
      msg: l10n.savedToGroup(result.group.name),
      status: SnackBarStatus.success,
      actionText: l10n.change,
      onAction: () {
        if (!context.mounted) return;
        _showChangeGroupSheet(
          context,
          cubit: cubit,
          currentGroup: result.group,
          l10n: l10n,
        );
      },
    );
  }

  Future<void> _showChangeGroupSheet(
    BuildContext context, {
    required ContentDetailCubit cubit,
    required FlashcardGroupEntity currentGroup,
    required AppLocalizations l10n,
  }) {
    final allGroups = cubit.state.allFlashcardGroups;
    return FlashcardGroupPickerSheet.show(
      context: context,
      title: l10n.chooseFlashcardGroup,
      groups: allGroups.isEmpty ? [currentGroup] : allGroups,
      categories: cubit.state.categories,
      selectedGroup: currentGroup,
      onGroupSelected: (targetGroup) async {
        if (targetGroup.id == currentGroup.id) return;
        await cubit.moveToFlashcardGroup(
          fromGroupId: currentGroup.id,
          toGroupId: targetGroup.id,
        );
        ToastHelper.show(
          msg: l10n.movedToGroup(targetGroup.name),
          status: ToastStatus.success,
        );
      },
      onCreateGroupAndSelect:
          (
            newGroupName, {
            fillWithContent = false,
            categoryId,
            type,
            region,
          }) async {
            final created = await cubit.createAndMoveToFlashcardGroup(
              fromGroupId: currentGroup.id,
              newGroupName: newGroupName,
              fillContentCount: fillWithContent
                  ? AppConstants.quizQuestionCount
                  : 0,
              fillCategoryId: fillWithContent ? categoryId : null,
              fillType: fillWithContent ? type : null,
              fillRegion: fillWithContent ? region : null,
            );
            if (created != null) {
              ToastHelper.show(
                msg: l10n.movedToGroup(created.name),
                status: ToastStatus.success,
              );
            }
          },
      onRemoveFromGroup: () async {
        await cubit.removeFromFlashcardGroup(currentGroup.id);
        ToastHelper.show(msg: l10n.removedFromGroup, status: ToastStatus.info);
      },
    );
  }
}
