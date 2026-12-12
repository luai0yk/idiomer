import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/dialog_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/flashcards/domain/entities/flashcard_group_entity.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:idiomer/features/flashcards/presentation/cubit/flashcards_state.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_group_card.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcard_group_dialog.dart';
import 'package:idiomer/features/flashcards/presentation/widgets/flashcards_header.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/buttons/my_floating_button.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

class FlashcardsPage extends StatelessWidget {
  const FlashcardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      floatingActionButton:
          BlocSelector<FlashcardsCubit, FlashcardsState, bool>(
            selector: (state) =>
                state.status == FlashcardsStatus.loaded &&
                state.groups.isNotEmpty,
            builder: (context, hasGroups) {
              if (!hasGroups) return const SizedBox.shrink();
              return Padding(
                padding: .only(bottom: context.setSize(70)),
                child: MyFloatingButton(
                  icon: AppIcons.add,
                  tooltip: l10n.newGroup,
                  onPressed: () => _showCreateDialog(context, l10n),
                ),
              );
            },
          ),
      body: ScrollUnderHeaderColumn(
        headerBuilder: (context, showBottomBorder) =>
            BlocSelector<FlashcardsCubit, FlashcardsState, bool>(
              selector: (state) => state.groups.isNotEmpty,
              builder: (context, hasGroups) {
                return FlashcardsHeader(
                  title: l10n.flashcards,
                  showBottomBorder: showBottomBorder,
                  actions: [
                    if (hasGroups)
                      MyIconButton.ghost(
                        icon: AppIcons.clear,
                        iconColor: colorScheme.primary,
                        tooltip: l10n.clearAll,
                        onPressed: () => _confirmClearAll(context, l10n),
                      ),
                    MyIconButton.ghost(
                      icon: AppIcons.settings,
                      tooltip: l10n.settings,
                      iconColor: colorScheme.primary,
                      onPressed: () => context.push(AppRoutes.settings),
                    ),
                  ],
                );
              },
            ),
        body: BlocBuilder<FlashcardsCubit, FlashcardsState>(
          builder: (context, state) {
            if (state.status == FlashcardsStatus.initial ||
                state.status == FlashcardsStatus.loading) {
              return _buildCenteredState(
                context,
                MyLoadingState(label: l10n.loadingFlashcards),
              );
            }

            if (state.status == FlashcardsStatus.error) {
              return _buildCenteredState(
                context,
                MyEmptyState(
                  icon: AppIcons.error,
                  title: l10n.somethingWentWrong,
                  subtitle: l10n.loadErrorSubtitle,
                  actionText: l10n.retry,
                  onAction: () => context.read<FlashcardsCubit>().watchAll(),
                ),
              );
            }

            if (state.groups.isEmpty) {
              return _buildCenteredState(
                context,
                MyEmptyState(
                  icon: AppIcons.flashcards,
                  title: l10n.noFlashcardsYet,
                  subtitle: l10n.noFlashcardsSubtitle,
                  actionText: l10n.createGroup,
                  onAction: () => _showCreateDialog(context, l10n),
                ),
              );
            }

            return ListView.separated(
              padding: EdgeInsets.fromLTRB(
                context.spaceM,
                context.spaceS,
                context.spaceM,
                context.setSize(150),
              ),
              itemCount: state.groups.length,
              separatorBuilder: (_, _) => context.verticalSpace(10),
              itemBuilder: (context, index) {
                final group = state.groups[index];
                return FlashcardGroupCard(
                  group: group,
                  onTap: () {
                    if (group.contentCount == 0) {
                      ToastHelper.show(
                        msg:
                            '${l10n.noGroupCardsTitle}: ${l10n.noGroupCardsSubtitle}',
                        longSec: 3,
                        status: ToastStatus.info,
                        preventDuplication: true,
                      );
                      return;
                    }
                    context.push(AppRoutes.flashcardStudyPath(group.id));
                  },
                  onTakeQuiz:
                      group.contentCount >= AppConstants.quizQuestionCount
                      ? () => context.push(
                          AppRoutes.groupQuizSessionPath(
                            group.id,
                            groupName: group.name,
                          ),
                        )
                      : null,
                  onRename: () => _showRenameDialog(context, group, l10n),
                  onDelete: () => _confirmDeleteGroup(context, group, l10n),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCenteredState(BuildContext context, Widget child) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context, AppLocalizations l10n) {
    final cubit = context.read<FlashcardsCubit>();
    FlashcardGroupDialog.showCreate(
      context: context,
      categories: cubit.state.categories,
      onCreate:
          (name, {fillWithContent = false, categoryId, type, region}) async {
            await cubit.createGroup(
              name,
              fillContentCount: fillWithContent
                  ? AppConstants.quizQuestionCount
                  : 0,
              fillCategoryId: fillWithContent ? categoryId : null,
              fillType: fillWithContent ? type : null,
              fillRegion: fillWithContent ? region : null,
            );
            ToastHelper.show(
              msg: l10n.groupCreated,
              status: ToastStatus.success,
            );
          },
    );
  }

  void _showRenameDialog(
    BuildContext context,
    FlashcardGroupEntity group,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<FlashcardsCubit>();
    FlashcardGroupDialog.showRename(
      context: context,
      currentName: group.name,
      onRename: (newName) async {
        await cubit.renameGroup(group.id, newName);
        ToastHelper.show(msg: l10n.groupRenamed, status: ToastStatus.success);
      },
    );
  }

  void _confirmDeleteGroup(
    BuildContext context,
    FlashcardGroupEntity group,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<FlashcardsCubit>();
    DialogHelper.show(
      child: MyDialog(
        status: DialogStatus.danger,
        statusIcon: AppIcons.delete,
        title: l10n.deleteGroupTitle,
        content: l10n.deleteGroupMessage(group.name),
        primaryButton: DialogButton(
          text: l10n.delete,
          onPressed: () async {
            await cubit.deleteGroup(group.id);
            ToastHelper.show(msg: l10n.groupDeleted, status: ToastStatus.danger);
          },
        ),
        secondaryButton: DialogButton(text: l10n.cancel),
      ),
    );
  }

  void _confirmClearAll(BuildContext context, AppLocalizations l10n) {
    final cubit = context.read<FlashcardsCubit>();
    DialogHelper.show(
      child: MyDialog(
        status: DialogStatus.danger,
        statusIcon: AppIcons.clear,
        title: l10n.clearAllFlashcardsTitle,
        content: l10n.clearAllFlashcardsMessage,
        primaryButton: DialogButton(
          text: l10n.clearAll,
          timerSeconds: 10,
          onPressed: () async {
            await cubit.clearAllGroups();
            ToastHelper.show(
              msg: l10n.allFlashcardsCleared,
              status: ToastStatus.danger,
            );
          },
        ),
        secondaryButton: DialogButton(text: l10n.cancel),
      ),
    );
  }
}
