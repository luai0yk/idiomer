import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_state.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempts_bottom_sheet.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_review_question_card.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_review_summary_card.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';

/// Read-only review screen for a completed quiz attempt, shown both after
/// finishing a quiz session and when inspecting an attempt from history.
class QuizReviewPage extends StatefulWidget {
  final int attemptId;
  final String? title;

  const QuizReviewPage({super.key, required this.attemptId, this.title});

  @override
  State<QuizReviewPage> createState() => _QuizReviewPageState();
}

class _QuizReviewPageState extends State<QuizReviewPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<QuizReviewCubit>().loadReview(widget.attemptId);
      }
    });
  }

  @override
  void didUpdateWidget(covariant QuizReviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attemptId != widget.attemptId) {
      context.read<QuizReviewCubit>().loadReview(widget.attemptId);
    }
  }

  void _tryAgain(BuildContext context, QuizAttemptReviewEntity review) {
    final questions = review.items
        .map((item) => item.question)
        .where((question) => question.options.isNotEmpty)
        .toList();
    if (questions.isEmpty) return;

    context.pushReplacement(
      AppRoutes.quizSession,
      extra: QuizSessionArgs(
        repeatQuestions: questions,
        retryAttemptId: review.attempt.id,
        title: widget.title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: ScrollUnderHeaderColumn(
        headerBuilder: (context, showBottomBorder) => QuizHeader(
          title: l10n.reviewAnswers,
          showBottomBorder: showBottomBorder,
        ),
        body: BlocBuilder<QuizReviewCubit, QuizReviewState>(
          builder: (context, state) {
            if (state.status == QuizReviewStatus.initial ||
                state.status == QuizReviewStatus.loading) {
              return Center(child: MyLoadingState(label: l10n.loadingReview));
            }

            if (state.status == QuizReviewStatus.error) {
              return Center(
                child: MyEmptyState(
                  icon: AppIcons.error,
                  title: l10n.somethingWentWrong,
                  subtitle: l10n.loadErrorSubtitle,
                  actionText: l10n.retry,
                  onAction: () => context.read<QuizReviewCubit>().retry(),
                ),
              );
            }

            final review = state.review;
            if (state.status == QuizReviewStatus.notFound || review == null) {
              return Center(
                child: MyEmptyState(
                  icon: AppIcons.help,
                  title: l10n.quizAttemptNotFound,
                  subtitle: l10n.noDataSubtitle,
                ),
              );
            }

            return _buildReviewContent(context, review, l10n);
          },
        ),
      ),
    );
  }

  Widget _buildReviewContent(
    BuildContext context,
    QuizAttemptReviewEntity review,
    AppLocalizations l10n,
  ) {
    final canTryAgain = review.items.any(
      (item) => item.question.options.isNotEmpty,
    );

    return SafeArea(
      top: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          context.spaceM,
          context.spaceS,
          context.spaceM,
          context.spaceXl,
        ),
        children: [
          QuizReviewSummaryCard(
            attempt: review.attempt,
            onTryAgain: canTryAgain ? () => _tryAgain(context, review) : null,
            onShowAttempts: review.attempt.repeatCount > 0
                ? () => QuizAttemptsBottomSheet.show(
                    context,
                    logs: review.attemptLogs,
                  )
                : null,
          ),
          context.verticalSpace(16),
          if (review.items.isEmpty)
            MyEmptyState(
              icon: AppIcons.help,
              title: l10n.noData,
              subtitle: l10n.noDataSubtitle,
              size: MyEmptyStateSize.small,
            )
          else
            for (int i = 0; i < review.items.length; i++) ...[
              if (i > 0) context.verticalSpace(12),
              QuizReviewQuestionCard(
                index: i + 1,
                total: review.items.length,
                item: review.items[i],
              ),
            ],
        ],
      ),
    );
  }
}
