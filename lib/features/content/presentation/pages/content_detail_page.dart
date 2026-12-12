import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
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
    if (context.read<ContentDetailCubit>().state.status ==
        ContentDetailStatus.initial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<ContentDetailCubit>().watchContent(widget.contentId);
        }
      });
    }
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

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: ScrollUnderHeaderColumn(
        headerBuilder: (context, showBottomBorder) =>
            BlocSelector<
              ContentDetailCubit,
              ContentDetailState,
              ({ContentDetailEntity? content, bool isInFlashcards})
            >(
              selector: (state) => (
                content: state.content,
                isInFlashcards: state.isInFlashcards,
              ),
              builder: (context, headerState) {
                final content = headerState.content;
                return ContentDetailHeader(
                  title: l10n.details,
                  showBottomBorder: showBottomBorder,
                  actions: content == null
                      ? const []
                      : [
                          MyFavoriteButton(
                            initialIsFavorite: content.isFavorite,
                            iconColor: colorScheme.primary,
                            onChanged: (_) => context
                                .read<ContentDetailCubit>()
                                .toggleFavorite(),
                          ),
                          MyIconButton.ghost(
                            icon: headerState.isInFlashcards
                                ? AppIcons.flashcardsFilled
                                : AppIcons.flashcards,
                            iconColor: colorScheme.primary,
                            tooltip: l10n.addToFlashcards,
                            autoLoading: false,
                            onPressed: () => _handleFlashcardAction(
                              context,
                              context.read<ContentDetailCubit>().state,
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
                );
              },
            ),
        body: BlocBuilder<ContentDetailCubit, ContentDetailState>(
          buildWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.content != curr.content ||
              prev.errorMessage != curr.errorMessage,
          builder: (context, state) => _buildBody(context, state, l10n),
        ),
      ),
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
    final items = _buildSectionItems(
      content,
      l10n: l10n,
      showTranslation: showTranslation,
    );

    return SelectionArea(
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          context.spaceM,
          context.spaceM,
          context.spaceM,
          context.spaceXxl,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) => _buildSectionItem(
          context,
          items[index],
          content,
          l10n,
          showTranslation,
        ),
      ),
    );
  }

  List<_DetailListItem> _buildSectionItems(
    ContentDetailEntity content, {
    required AppLocalizations l10n,
    required bool showTranslation,
  }) {
    final items = <_DetailListItem>[const _DetailHeroItem()];

    if (content.variants.isNotEmpty) {
      items.add(
        _DetailTitleItem(
          title: l10n.alsoPhrasedAs,
          icon: AppIcons.content,
          topSpace: 20,
        ),
      );
      items.add(const _DetailVariantsItem());
    }

    if (content.definitions.isNotEmpty) {
      items.add(
        _DetailTitleItem(
          title: content.definitions.length > 1 ? l10n.meanings : l10n.meaning,
          icon: AppIcons.info,
          topSpace: 20,
        ),
      );
      for (int i = 0; i < content.definitions.length; i++) {
        items.add(
          _DetailDefinitionItem(
            definition: content.definitions[i],
            index: i + 1,
            showIndex: content.definitions.length > 1,
            topSpace: 8,
          ),
        );
      }
    }

    if (content.examples.isNotEmpty) {
      items.add(
        _DetailTitleItem(
          title: content.examples.length > 1 ? l10n.examples : l10n.example,
          icon: AppIcons.text,
          topSpace: 20,
        ),
      );
      for (int i = 0; i < content.examples.length; i++) {
        items.add(
          _DetailExampleItem(
            example: content.examples[i],
            index: i + 1,
            showIndex: content.examples.length > 1,
            topSpace: 8,
          ),
        );
      }
    }

    if (ContentDetailNotesCard.hasNotes(
      content,
      showTranslation: showTranslation,
    )) {
      items.add(
        _DetailTitleItem(title: l10n.notes, icon: AppIcons.notes, topSpace: 20),
      );
      items.add(const _DetailNotesItem());
    }

    return items;
  }

  Widget _buildSectionItem(
    BuildContext context,
    _DetailListItem item,
    ContentDetailEntity content,
    AppLocalizations l10n,
    bool showTranslation,
  ) {
    final ttsListenable = _ttsService?.activeUtteranceId;

    return switch (item) {
      _DetailHeroItem() => _UtteranceSpeakingBuilder(
        listenable: ttsListenable,
        utteranceId: 'content_${content.id}',
        builder: (context, isSpeaking) => ContentDetailHeroCard(
          content: content,
          isSpeaking: isSpeaking,
          onSpeak: _ttsService == null
              ? null
              : () => _speakText(
                  content.englishText,
                  utteranceId: 'content_${content.id}',
                ),
          onCopy: () => _copyText(
            showTranslation && content.arabicText.trim().isNotEmpty
                ? '${content.englishText}\n${content.arabicText}'
                : content.englishText,
            l10n.copiedToClipboard,
          ),
        ),
      ),
      _DetailTitleItem(:final title, :final icon, :final topSpace) => Padding(
        padding: EdgeInsets.only(top: context.setSize(topSpace)),
        child: ContentDetailSectionTitle(title: title, icon: icon),
      ),
      _DetailVariantsItem() => Padding(
        padding: EdgeInsets.only(top: context.setSize(8)),
        child: _VariantUtteranceBuilder(
          listenable: ttsListenable,
          builder: (context, activeId) => ContentDetailVariantsSection(
            variants: content.variants,
            activeUtteranceId: activeId,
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
        ),
      ),
      _DetailDefinitionItem(
        :final definition,
        :final index,
        :final showIndex,
        :final topSpace,
      ) =>
        Padding(
          padding: EdgeInsets.only(top: context.setSize(topSpace)),
          child: _UtteranceSpeakingBuilder(
            listenable: ttsListenable,
            utteranceId: 'def_${definition.id}',
            builder: (context, isSpeaking) => ContentDetailDefinitionCard(
              definition: definition,
              showIndex: showIndex,
              index: index,
              showTranslation: showTranslation,
              activeUtteranceId: isSpeaking ? 'def_${definition.id}' : null,
              onSpeak: _ttsService == null
                  ? null
                  : (text, id) => _speakText(text, utteranceId: id),
              onCopy: (text) => _copyText(text, l10n.copiedToClipboard),
            ),
          ),
        ),
      _DetailExampleItem(
        :final example,
        :final index,
        :final showIndex,
        :final topSpace,
      ) =>
        Padding(
          padding: EdgeInsets.only(top: context.setSize(topSpace)),
          child: _UtteranceSpeakingBuilder(
            listenable: ttsListenable,
            utteranceId: 'ex_${example.id}',
            builder: (context, isSpeaking) => ContentDetailExampleCard(
              example: example,
              showIndex: showIndex,
              index: index,
              showTranslation: showTranslation,
              activeUtteranceId: isSpeaking ? 'ex_${example.id}' : null,
              onSpeak: _ttsService == null
                  ? null
                  : (text, id) => _speakText(text, utteranceId: id),
              onCopy: (text) => _copyText(text, l10n.copiedToClipboard),
            ),
          ),
        ),
      _DetailNotesItem() => Padding(
        padding: EdgeInsets.only(top: context.setSize(8)),
        child: ContentDetailNotesCard(
          content: content,
          showTranslation: showTranslation,
        ),
      ),
    };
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
        ToastHelper.show(msg: l10n.removedFromGroup, status: ToastStatus.danger);
      },
    );
  }
}

sealed class _DetailListItem {
  const _DetailListItem();
}

final class _DetailHeroItem extends _DetailListItem {
  const _DetailHeroItem();
}

final class _DetailTitleItem extends _DetailListItem {
  final String title;
  final IconData icon;
  final double topSpace;

  const _DetailTitleItem({
    required this.title,
    required this.icon,
    required this.topSpace,
  });
}

final class _DetailVariantsItem extends _DetailListItem {
  const _DetailVariantsItem();
}

final class _DetailDefinitionItem extends _DetailListItem {
  final ContentDefinitionEntity definition;
  final int index;
  final bool showIndex;
  final double topSpace;

  const _DetailDefinitionItem({
    required this.definition,
    required this.index,
    required this.showIndex,
    required this.topSpace,
  });
}

final class _DetailExampleItem extends _DetailListItem {
  final ContentExampleEntity example;
  final int index;
  final bool showIndex;
  final double topSpace;

  const _DetailExampleItem({
    required this.example,
    required this.index,
    required this.showIndex,
    required this.topSpace,
  });
}

final class _DetailNotesItem extends _DetailListItem {
  const _DetailNotesItem();
}

/// Rebuilds its child only when [utteranceId] starts or stops speaking,
/// avoiding whole-page rebuilds on TTS playback state changes.
class _UtteranceSpeakingBuilder extends StatefulWidget {
  final ValueListenable<String?>? listenable;
  final String utteranceId;
  final Widget Function(BuildContext context, bool isSpeaking) builder;

  const _UtteranceSpeakingBuilder({
    required this.listenable,
    required this.utteranceId,
    required this.builder,
  });

  @override
  State<_UtteranceSpeakingBuilder> createState() =>
      _UtteranceSpeakingBuilderState();
}

class _UtteranceSpeakingBuilderState extends State<_UtteranceSpeakingBuilder> {
  late bool _isSpeaking;

  @override
  void initState() {
    super.initState();
    _isSpeaking = widget.listenable?.value == widget.utteranceId;
    widget.listenable?.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant _UtteranceSpeakingBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable?.removeListener(_onChanged);
      widget.listenable?.addListener(_onChanged);
    }
    _isSpeaking = widget.listenable?.value == widget.utteranceId;
  }

  void _onChanged() {
    final next = widget.listenable?.value == widget.utteranceId;
    if (next != _isSpeaking && mounted) {
      setState(() => _isSpeaking = next);
    }
  }

  @override
  void dispose() {
    widget.listenable?.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isSpeaking);
}

/// Rebuilds the variants strip only when a variant utterance ID changes.
class _VariantUtteranceBuilder extends StatefulWidget {
  final ValueListenable<String?>? listenable;
  final Widget Function(BuildContext context, String? activeVariantId) builder;

  const _VariantUtteranceBuilder({
    required this.listenable,
    required this.builder,
  });

  @override
  State<_VariantUtteranceBuilder> createState() =>
      _VariantUtteranceBuilderState();
}

class _VariantUtteranceBuilderState extends State<_VariantUtteranceBuilder> {
  String? _activeVariantId;

  String? _extractVariantId(String? value) =>
      (value != null && value.startsWith('var_')) ? value : null;

  @override
  void initState() {
    super.initState();
    _activeVariantId = _extractVariantId(widget.listenable?.value);
    widget.listenable?.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant _VariantUtteranceBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable?.removeListener(_onChanged);
      widget.listenable?.addListener(_onChanged);
    }
    _activeVariantId = _extractVariantId(widget.listenable?.value);
  }

  void _onChanged() {
    final next = _extractVariantId(widget.listenable?.value);
    if (next != _activeVariantId && mounted) {
      setState(() => _activeVariantId = next);
    }
  }

  @override
  void dispose() {
    widget.listenable?.removeListener(_onChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _activeVariantId);
}
