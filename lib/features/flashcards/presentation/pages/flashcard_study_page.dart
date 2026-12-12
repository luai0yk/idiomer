import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/services/tts/tts_service.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/dialog_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/domain/usecases/delete_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/get_group_study_cards_usecase.dart';
import 'package:idiomer/features/flashcards/domain/usecases/watch_flashcard_group_usecase.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_back_card.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_front_card.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_group_items_sheet.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcards_header.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flippable_flashcard.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_popup_menu.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_bar.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

enum _StudyMenuAction { showCards, takeQuiz, delete }

class FlashcardStudyPage extends StatefulWidget {
  final int groupId;
  final GetGroupStudyCardsUseCase getStudyCards;
  final WatchFlashcardGroupUseCase? watchGroup;
  final DeleteFlashcardGroupUseCase? deleteGroup;
  final TtsService? ttsService;

  const FlashcardStudyPage({
    super.key,
    required this.groupId,
    required this.getStudyCards,
    this.watchGroup,
    this.deleteGroup,
    this.ttsService,
  });

  @override
  State<FlashcardStudyPage> createState() => _FlashcardStudyPageState();
}

class _FlashcardStudyPageState extends State<FlashcardStudyPage> {
  late final PageController _pageController;
  StreamSubscription<FlashcardGroupEntity?>? _groupSub;
  DeleteFlashcardGroupUseCase? _deleteGroup;
  TtsService? _ttsService;
  String? _groupName;
  List<ContentDetailEntity> _cards = const [];
  bool _isLoading = true;
  bool _hasError = false;
  int _currentIndex = 0;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _deleteGroup =
        widget.deleteGroup ??
        (sl.isRegistered<DeleteFlashcardGroupUseCase>()
            ? sl<DeleteFlashcardGroupUseCase>()
            : null);
    _ttsService =
        widget.ttsService ??
        (sl.isRegistered<TtsService>() ? sl<TtsService>() : null);
    _groupSub = widget.watchGroup?.call(widget.groupId).listen((group) {
      if (!mounted || group == null) return;
      if (_groupName != group.name) {
        setState(() => _groupName = group.name);
      }
    });
    _loadCards();
  }

  @override
  void dispose() {
    final tts = _ttsService;
    if (tts != null && tts.activeUtteranceId.value != null) {
      Future.microtask(tts.stop);
    }
    _groupSub?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _stopTts() {
    final tts = _ttsService;
    if (tts != null && tts.activeUtteranceId.value != null) {
      tts.stop();
    }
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

  Future<void> _loadCards() async {
    _stopTts();
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final cards = await widget.getStudyCards(widget.groupId);
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _currentIndex = 0;
        _isFlipped = false;
        _isLoading = false;
      });
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _autoplayCurrentCard();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _autoplayCurrentCard() {
    if (!mounted || _isFlipped || _cards.isEmpty) return;
    if (_ttsService == null) return;
    if (!SettingsHelper.readFlashcardAutoplay(context)) return;
    final card = _cards[_currentIndex];
    _speakText(
      card.englishText,
      utteranceId: FlashcardBackCard.contentUtteranceId(card.id),
    );
  }

  void _shuffleCards() {
    if (_cards.length < 2) return;
    _stopTts();
    final shuffled = List<ContentDetailEntity>.from(_cards)..shuffle();
    setState(() {
      _cards = shuffled;
      _currentIndex = 0;
      _isFlipped = false;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
    _autoplayCurrentCard();
  }

  void _goTo(int index) {
    if (index < 0 || index >= _cards.length) return;
    final jumpDistance = (index - _currentIndex).abs();
    if (jumpDistance > 0) {
      _stopTts();
    }
    setState(() {
      _currentIndex = index;
      _isFlipped = false;
    });
    if (_pageController.hasClients) {
      if (jumpDistance > 1) {
        _pageController.jumpToPage(index);
      } else {
        _pageController.animateToPage(
          index,
          duration: AppDurations.medium,
          curve: Curves.easeOutCubic,
        );
      }
    }
    if (jumpDistance > 0) {
      _autoplayCurrentCard();
    }
  }

  void _showCardsSheet(AppLocalizations l10n) {
    if (_cards.isEmpty) return;
    FlashcardGroupItemsSheet.show(
      context: context,
      title: _groupName ?? l10n.flashcards,
      cards: _cards,
      currentIndex: _currentIndex,
      onSelectCard: _goTo,
    );
  }

  void _startGroupQuiz() {
    if (_cards.length < AppConstants.quizQuestionCount) return;
    _stopTts();
    context.push(
      AppRoutes.groupQuizSessionPath(widget.groupId, groupName: _groupName),
    );
  }

  Future<void> _confirmDeleteGroup(AppLocalizations l10n) async {
    final deleteGroup = _deleteGroup;
    if (deleteGroup == null) return;

    final groupLabel = _groupName ?? l10n.flashcards;
    var deleted = false;
    var deleteFailed = false;

    await DialogHelper.show(
      child: MyDialog(
        status: DialogStatus.danger,
        statusIcon: AppIcons.delete,
        title: l10n.deleteGroupTitle,
        content: l10n.deleteGroupMessage(groupLabel),
        primaryButton: DialogButton(
          text: l10n.delete,
          onPressed: () async {
            try {
              await deleteGroup(widget.groupId);
              deleted = true;
            } catch (_) {
              deleteFailed = true;
            }
          },
        ),
        secondaryButton: DialogButton(text: l10n.cancel),
      ),
    );

    if (deleteFailed) {
      ToastHelper.show(
        msg: l10n.somethingWentWrong,
        status: ToastStatus.danger,
      );
      return;
    }

    if (!deleted || !mounted) return;
    _stopTts();
    ToastHelper.show(msg: l10n.groupDeleted, status: ToastStatus.danger);
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.flashcards);
      }
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final canTakeQuiz = _cards.length >= AppConstants.quizQuestionCount;
    final canDelete = _deleteGroup != null;
    final showMenu = !_isLoading && (_cards.isNotEmpty || canDelete);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          FlashcardsHeader(
            title: _groupName ?? l10n.study,
            withLeading: true,
            trailing: !showMenu
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_cards.length > 1)
                        MyIconButton.ghost(
                          icon: AppIcons.shuffle,
                          iconColor: colorScheme.primary,
                          tooltip: l10n.shuffle,
                          onPressed: _shuffleCards,
                        ),
                      MyPopupMenu<_StudyMenuAction>(
                        iconColor: colorScheme.primary,
                        items: [
                          MyPopupMenuItem(
                            value: _StudyMenuAction.showCards,
                            label: l10n.showCards,
                            icon: AppIcons.content,
                            enabled: _cards.isNotEmpty,
                          ),
                          MyPopupMenuItem(
                            value: _StudyMenuAction.takeQuiz,
                            label: l10n.takeQuiz,
                            icon: AppIcons.help,
                            enabled: canTakeQuiz,
                          ),
                          if (canDelete)
                            MyPopupMenuItem(
                              value: _StudyMenuAction.delete,
                              label: l10n.delete,
                              icon: AppIcons.delete,
                              color: extendedColors.danger.color,
                            ),
                        ],
                        onSelected: (action) {
                          switch (action) {
                            case _StudyMenuAction.showCards:
                              _showCardsSheet(l10n);
                            case _StudyMenuAction.takeQuiz:
                              _startGroupQuiz();
                            case _StudyMenuAction.delete:
                              _confirmDeleteGroup(l10n);
                          }
                        },
                      ),
                    ],
                  ),
          ),
          Expanded(child: _buildBody(context, l10n)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) {
      return Center(child: MyLoadingState(label: l10n.loadingFlashcards));
    }

    if (_hasError) {
      return Center(
        child: MyEmptyState(
          icon: AppIcons.error,
          title: l10n.somethingWentWrong,
          subtitle: l10n.loadErrorSubtitle,
          actionText: l10n.retry,
          onAction: _loadCards,
        ),
      );
    }

    if (_cards.isEmpty) {
      return Center(
        child: MyEmptyState(
          icon: AppIcons.flashcards,
          title: l10n.noGroupCardsTitle,
          subtitle: l10n.noGroupCardsSubtitle,
        ),
      );
    }

    final progress = (_currentIndex + 1) / _cards.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(top: context.spaceS, bottom: context.spaceM),
        child: Column(
          children: [
            Padding(
              padding: context.insetsHorizontalM,
              child: MyProgressBar(
                value: progress,
                label: l10n.flashcardProgress(_currentIndex + 1, _cards.length),
                showPercentage: true,
              ),
            ),
            context.verticalSpace(8),
            Expanded(
              child: _ttsService == null
                  ? _buildCardPager(null)
                  : ValueListenableBuilder<String?>(
                      valueListenable: _ttsService!.activeUtteranceId,
                      builder: (context, activeUtteranceId, _) =>
                          _buildCardPager(activeUtteranceId),
                    ),
            ),
            context.verticalSpace(8),
            Padding(
              padding: context.insetsHorizontalM,
              child: Row(
                children: [
                  Expanded(
                    child: MyButton.outlinedNeutral(
                      text: l10n.previous,
                      isDisabled: _currentIndex == 0,
                      onPressed: () => _goTo(_currentIndex - 1),
                    ),
                  ),
                  context.horizontalSpace(10),
                  Expanded(
                    child: MyButton.primary(
                      text: l10n.next,
                      isDisabled: _currentIndex >= _cards.length - 1,
                      onPressed: () => _goTo(_currentIndex + 1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPager(String? activeUtteranceId) {
    return PageView.builder(
      controller: _pageController,
      pageSnapping: true,
      clipBehavior: Clip.none,
      itemCount: _cards.length,
      onPageChanged: (index) {
        final pageChanged = _currentIndex != index;
        if (pageChanged) {
          _stopTts();
        }
        if (pageChanged || _isFlipped) {
          setState(() {
            _currentIndex = index;
            _isFlipped = false;
          });
        }
        if (pageChanged) {
          _autoplayCurrentCard();
        }
      },
      itemBuilder: (context, index) {
        final card = _cards[index];
        final contentUtteranceId = FlashcardBackCard.contentUtteranceId(
          card.id,
        );
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.spaceM,
            vertical: context.spaceS,
          ),
          child: FlippableFlashcard(
            cardId: card.id,
            isFlipped: index == _currentIndex && _isFlipped,
            onTap: () {
              if (index == _currentIndex) {
                setState(() => _isFlipped = !_isFlipped);
              }
            },
            front: FlashcardFrontCard(
              card: card,
              isSpeaking: activeUtteranceId == contentUtteranceId,
              onSpeak: _ttsService == null
                  ? null
                  : () => _speakText(
                      card.englishText,
                      utteranceId: contentUtteranceId,
                    ),
            ),
            back: FlashcardBackCard(
              card: card,
              activeUtteranceId: activeUtteranceId,
              onSpeak: _ttsService == null
                  ? null
                  : (text, utteranceId) =>
                        _speakText(text, utteranceId: utteranceId),
            ),
          ),
        );
      },
    );
  }
}
