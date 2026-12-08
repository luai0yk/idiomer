import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/ui/dialog_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_overview_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_overview_state.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/utils/quiz_section_picker_helper.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempt_history_card.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempts_bottom_sheet.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_stat_card.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

class QuizOverviewPage extends StatelessWidget {
  const QuizOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: ScrollUnderHeaderColumn(
        headerBuilder: (context, showBottomBorder) =>
            BlocSelector<QuizOverviewCubit, QuizOverviewState, bool>(
              selector: (state) => state.stats.hasCompletedQuiz,
              builder: (context, hasQuizzes) {
                return QuizHeader(
                  title: l10n.quizOverview,
                  showBottomBorder: showBottomBorder,
                  actions: [
                    if (hasQuizzes)
                      MyIconButton.ghost(
                        icon: AppIcons.clear,
                        iconColor: colorScheme.primary,
                        tooltip: l10n.clearAll,
                        onPressed: () => _confirmClearAll(context, l10n),
                      ),
                  ],
                );
              },
            ),
        body: BlocBuilder<QuizOverviewCubit, QuizOverviewState>(
          builder: (context, state) {
            if (state.status == QuizOverviewStatus.initial ||
                state.status == QuizOverviewStatus.loading) {
              return Center(
                child: MyLoadingState(label: l10n.loadingQuizOverview),
              );
            }

            if (state.status == QuizOverviewStatus.error) {
              return Center(
                child: MyEmptyState(
                  icon: AppIcons.error,
                  title: l10n.loadErrorTitle,
                  subtitle: l10n.loadErrorSubtitle,
                  actionText: l10n.retry,
                  onAction: () =>
                      context.read<QuizOverviewCubit>().watchStats(),
                ),
              );
            }

            final stats = state.stats;
            if (!stats.hasCompletedQuiz) {
              return Center(
                child: Padding(
                  padding: context.insetsAllM,
                  child: MyEmptyState(
                    icon: AppIcons.help,
                    title: l10n.noQuizzesYet,
                    subtitle: l10n.noQuizzesSubtitle,
                    actionText: l10n.startQuiz,
                    onAction: () => context.push(AppRoutes.quizSession),
                  ),
                ),
              );
            }

            return ListView(
              padding: EdgeInsets.fromLTRB(
                context.spaceM,
                context.spaceS,
                context.spaceM,
                context.spaceXl,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: QuizStatCard(
                        icon: AppIcons.chart,
                        label: l10n.totalQuizzes,
                        value: '${stats.totalQuizzes}',
                        accentColor: colorScheme.primary,
                      ),
                    ),
                    context.horizontalSpace(12),
                    Expanded(
                      child: QuizStatCard(
                        icon: AppIcons.star,
                        label: l10n.averageScore,
                        value: '${stats.averagePercentage.round()}%',
                        accentColor: colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
                context.verticalSpace(12),
                _StartQuizCard(
                  title: l10n.newQuiz,
                  subtitle: l10n.quizFirstTimeSubtitle,
                  onStartRandomQuiz: () => context.push(AppRoutes.quizSession),
                  onCustomQuiz: () => QuizSectionPickerHelper.pickAndLaunchQuiz(
                    context,
                    categories: state.categories,
                  ),
                ),
                context.verticalSpace(22),
                Text(
                  l10n.quizHistory,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                context.verticalSpace(10),
                for (int i = 0; i < stats.attempts.length; i++) ...[
                  if (i > 0) context.verticalSpace(10),
                  QuizAttemptHistoryCard(
                    attempt: stats.attempts[i],
                    onTap: () => context.push(
                      AppRoutes.quizReviewPath(stats.attempts[i].id),
                    ),
                    onTryAgain: () =>
                        _retryAttempt(context, stats.attempts[i], l10n),
                    onShowAttempts: stats.attempts[i].repeatCount > 0
                        ? () => _showAttemptsSheet(
                            context,
                            stats.attempts[i],
                            l10n,
                          )
                        : null,
                    onDelete: () =>
                        _confirmDeleteAttempt(context, stats.attempts[i], l10n),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _retryAttempt(
    BuildContext context,
    QuizAttemptEntity attempt,
    AppLocalizations l10n,
  ) async {
    final cubit = context.read<QuizOverviewCubit>();
    try {
      final questions = await cubit.getAttemptQuestions(attempt.id);
      if (!context.mounted) return;
      if (questions.isEmpty) {
        ToastHelper.show(
          msg: l10n.notEnoughIdiomsForQuiz,
          status: ToastStatus.warning,
        );
        return;
      }
      context.push(
        AppRoutes.quizSession,
        extra: QuizSessionArgs(
          repeatQuestions: questions,
          retryAttemptId: attempt.id,
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ToastHelper.show(msg: l10n.loadErrorTitle, status: ToastStatus.danger);
    }
  }

  Future<void> _showAttemptsSheet(
    BuildContext context,
    QuizAttemptEntity attempt,
    AppLocalizations l10n,
  ) async {
    final cubit = context.read<QuizOverviewCubit>();
    try {
      final logs = await cubit.getAttemptLogs(attempt.id);
      if (!context.mounted) return;
      await QuizAttemptsBottomSheet.show(context, logs: logs);
    } catch (_) {
      if (!context.mounted) return;
      ToastHelper.show(msg: l10n.loadErrorTitle, status: ToastStatus.danger);
    }
  }

  void _confirmDeleteAttempt(
    BuildContext context,
    QuizAttemptEntity attempt,
    AppLocalizations l10n,
  ) {
    final cubit = context.read<QuizOverviewCubit>();
    DialogHelper.show(
      child: MyDialog(
        status: DialogStatus.danger,
        statusIcon: AppIcons.delete,
        title: l10n.deleteQuizTitle,
        content: l10n.deleteQuizMessage,
        primaryButton: DialogButton(
          text: l10n.delete,
          onPressed: () async {
            try {
              await cubit.deleteAttempt(attempt.id);
              ToastHelper.show(msg: l10n.quizDeleted, status: ToastStatus.info);
            } catch (_) {
              ToastHelper.show(
                msg: l10n.loadErrorTitle,
                status: ToastStatus.danger,
              );
            }
          },
        ),
        secondaryButton: DialogButton(text: l10n.cancel),
      ),
    );
  }

  void _confirmClearAll(BuildContext context, AppLocalizations l10n) {
    final cubit = context.read<QuizOverviewCubit>();
    DialogHelper.show(
      child: MyDialog(
        status: DialogStatus.danger,
        statusIcon: AppIcons.clear,
        title: l10n.clearQuizHistoryTitle,
        content: l10n.clearQuizHistoryMessage,
        primaryButton: DialogButton(
          text: l10n.clearAll,
          timerSeconds: 10,
          onPressed: () async {
            try {
              await cubit.clearAllAttempts();
              ToastHelper.show(
                msg: l10n.quizHistoryCleared,
                status: ToastStatus.info,
              );
            } catch (_) {
              ToastHelper.show(
                msg: l10n.loadErrorTitle,
                status: ToastStatus.danger,
              );
            }
          },
        ),
        secondaryButton: DialogButton(text: l10n.cancel),
      ),
    );
  }
}

class _StartQuizCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onStartRandomQuiz;
  final VoidCallback onCustomQuiz;

  const _StartQuizCard({
    required this.title,
    required this.subtitle,
    required this.onStartRandomQuiz,
    required this.onCustomQuiz,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final primary = colorScheme.primary;
    final baseSurface = colorScheme.surfaceContainerLow;

    return MyCard.bordered(
      color: Color.alphaBlend(primary.withValues(alpha: 0.08), baseSurface),
      borderColor: primary.withValues(alpha: 0.22),
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      onTap: onStartRandomQuiz,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -context.setSize(10),
            top: -context.setSize(16),
            child: Transform.rotate(
              angle: -0.18,
              child: MyIcon(
                icon: AppIcons.help,
                size: context.setSize(120),
                color: primary.withValues(alpha: 0.11),
              ),
            ),
          ),
          Padding(
            padding: context.insetsAllL,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                context.verticalSpace(6),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                context.verticalSpace(16),
                Wrap(
                  spacing: context.spaceS,
                  runSpacing: context.spaceS,
                  children: [
                    MyCard.filled(
                      color: primary,
                      borderRadius: context.brCircular,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.spaceM,
                        vertical: context.spaceS,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.startQuiz,
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                          context.horizontalSpace(6),
                          MyIcon(
                            icon: AppIcons.arrowForward(context),
                            color: colorScheme.onPrimary,
                            size: context.iconS,
                          ),
                        ],
                      ),
                    ),
                    MyCard.bordered(
                      color: colorScheme.surface.withValues(alpha: 0.7),
                      borderColor: primary.withValues(alpha: 0.35),
                      borderRadius: context.brCircular,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.spaceM,
                        vertical: context.spaceS,
                      ),
                      onTap: onCustomQuiz,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MyIcon(
                            icon: AppIcons.filter,
                            color: primary,
                            size: context.iconS,
                          ),
                          context.horizontalSpace(6),
                          Text(
                            l10n.customQuiz,
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
