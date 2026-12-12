import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/dialog_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_region.dart';
import 'package:idiomer/features/content/domain/entities/content_type.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_question_entity.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_session_state.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_question_view.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';

/// Optional launch arguments for [QuizSessionPage].
class QuizSessionArgs {
  final int? flashcardGroupId;
  final int? categoryId;
  final ContentType? type;
  final ContentRegion? region;
  final String? title;
  final List<QuizQuestionEntity>? repeatQuestions;
  final int? retryAttemptId;

  const QuizSessionArgs({
    this.flashcardGroupId,
    this.categoryId,
    this.type,
    this.region,
    this.title,
    this.repeatQuestions,
    this.retryAttemptId,
  });
}

class QuizSessionPage extends StatelessWidget {
  final String? title;

  const QuizSessionPage({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return BlocConsumer<QuizSessionCubit, QuizSessionState>(
      listenWhen: (previous, current) =>
          previous.status != QuizSessionStatus.completed &&
          current.status == QuizSessionStatus.completed &&
          current.savedAttempt != null,
      listener: (context, state) {
        final attempt = state.savedAttempt;
        if (attempt == null) return;
        context.pushReplacement(
          AppRoutes.quizReviewPath(attempt.id, title: title),
        );
      },
      builder: (context, state) {
        final isInProgress = state.status == QuizSessionStatus.inProgress;

        return PopScope(
          canPop: !isInProgress,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && isInProgress) {
              _confirmExit(context, l10n);
            }
          },
          child: Scaffold(
            backgroundColor: colorScheme.surface,
            body: Column(
              children: [
                QuizHeader(
                  title: title ?? l10n.quickQuiz,
                  trailing: isInProgress
                      ? QuizTimerBadge(remainingSeconds: state.remainingSeconds)
                      : null,
                ),
                Expanded(child: _buildBody(context, state, l10n)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    QuizSessionState state,
    AppLocalizations l10n,
  ) {
    if (state.status == QuizSessionStatus.initial ||
        state.status == QuizSessionStatus.loading) {
      return Center(child: MyLoadingState(label: l10n.preparingQuiz));
    }

    if (state.status == QuizSessionStatus.completed) {
      return Center(child: MyLoadingState(label: l10n.loadingReview));
    }

    if (state.status == QuizSessionStatus.error) {
      return Center(
        child: MyEmptyState(
          icon: AppIcons.error,
          title: l10n.somethingWentWrong,
          subtitle: l10n.loadErrorSubtitle,
          actionText: l10n.retry,
          onAction: () => context.read<QuizSessionCubit>().restartQuiz(),
        ),
      );
    }

    if (state.status == QuizSessionStatus.empty) {
      return Center(
        child: Padding(
          padding: context.insetsAllM,
          child: MyEmptyState(
            icon: AppIcons.help,
            title: l10n.noEntriesYet,
            subtitle: l10n.notEnoughItemsForQuiz,
          ),
        ),
      );
    }

    return QuizQuestionView(state: state);
  }

  void _confirmExit(BuildContext context, AppLocalizations l10n) {
    DialogHelper.show(
      child: MyDialog(
        status: DialogStatus.standard,
        statusIcon: AppIcons.warning,
        title: l10n.leaveQuizTitle,
        content: l10n.leaveQuizMessage,
        primaryButton: DialogButton(
          text: l10n.leave,
          onPressed: () {
            if (context.mounted) {
              context.pop();
            }
          },
        ),
        secondaryButton: DialogButton(text: l10n.stay),
      ),
    );
  }
}
