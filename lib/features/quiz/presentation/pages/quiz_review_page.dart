import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/app/theme/extended_colors.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/formatters/date_time_formatter.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_entity.dart';
import 'package:idiomer/features/quiz/domain/entities/quiz_attempt_review_entity.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_cubit.dart';
import 'package:idiomer/features/quiz/presentation/cubit/quiz_review_state.dart';
import 'package:idiomer/features/quiz/presentation/pages/quiz_session_page.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_attempts_bottom_sheet.dart';
import 'package:idiomer/features/quiz/presentation/widgets/quiz_header.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_empty_state.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/misc/my_loading_state.dart';
import 'package:idiomer/shared/widgets/texts/highlighted_markup_text.dart';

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
              return Center(
                child: MyLoadingState(label: l10n.loadingQuizReview),
              );
            }

            if (state.status == QuizReviewStatus.error) {
              return Center(
                child: MyEmptyState(
                  icon: AppIcons.error,
                  title: l10n.loadErrorTitle,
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
                  title: l10n.reviewQuizNotFound,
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
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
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
          _ReviewSummaryCard(
            attempt: review.attempt,
            l10n: l10n,
            textTheme: textTheme,
            colorScheme: colorScheme,
            extendedColors: extendedColors,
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
              _ReadOnlyQuestionCard(
                index: i + 1,
                total: review.items.length,
                item: review.items[i],
                l10n: l10n,
                textTheme: textTheme,
                colorScheme: colorScheme,
                successColor: extendedColors.success.color,
                dangerColor: extendedColors.danger.color,
              ),
            ],
        ],
      ),
    );
  }
}

class _ReviewSummaryCard extends StatelessWidget {
  final QuizAttemptEntity attempt;
  final AppLocalizations l10n;
  final TextTheme textTheme;
  final ColorScheme colorScheme;
  final ExtendedColors extendedColors;
  final VoidCallback? onTryAgain;
  final VoidCallback? onShowAttempts;

  const _ReviewSummaryCard({
    required this.attempt,
    required this.l10n,
    required this.textTheme,
    required this.colorScheme,
    required this.extendedColors,
    required this.onTryAgain,
    required this.onShowAttempts,
  });

  @override
  Widget build(BuildContext context) {
    final primary = colorScheme.primary;
    final baseSurface = colorScheme.surfaceContainerLow;
    final pct = attempt.percentage.round();
    final scoreColor = pct >= 70
        ? extendedColors.success.color
        : (pct >= 40
              ? extendedColors.warning.color
              : extendedColors.danger.color);
    final backgroundIcon = _backgroundIconForStatus(attempt.status);

    return MyCard.bordered(
      color: Color.alphaBlend(primary.withValues(alpha: 0.08), baseSurface),
      borderColor: primary.withValues(alpha: 0.22),
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -context.setSize(10),
            top: -context.setSize(16),
            child: Transform.rotate(
              angle: -0.18,
              child: MyIcon(
                icon: backgroundIcon,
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
                  l10n.yourScore,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
                context.verticalSpace(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$pct%',
                      style: textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scoreColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    context.horizontalSpace(8),
                    Text(
                      '•',
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    context.horizontalSpace(8),
                    Text(
                      l10n.scoreOutOf(
                        attempt.correctAnswers,
                        attempt.totalQuestions,
                      ),
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                context.verticalSpace(10),
                Wrap(
                  spacing: context.spaceM,
                  runSpacing: context.spaceXs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _MetaItem(
                      icon: AppIcons.time,
                      label: _formatDuration(attempt.durationSeconds),
                      textTheme: textTheme,
                      colorScheme: colorScheme,
                    ),
                    _MetaItem(
                      icon: AppIcons.calendar,
                      label: DateTimeFormatter.formatDateTime(
                        attempt.completedAt,
                      ),
                      textTheme: textTheme,
                      colorScheme: colorScheme,
                    ),
                    if (attempt.repeatCount > 0)
                      _MetaItem(
                        label: l10n.repeatedCount(attempt.repeatCount),
                        textTheme: textTheme,
                        colorScheme: colorScheme,
                      ),
                  ],
                ),
                if (onTryAgain != null || onShowAttempts != null) ...[
                  context.verticalSpace(16),
                  Wrap(
                    spacing: context.spaceS,
                    runSpacing: context.spaceS,
                    children: [
                      if (onTryAgain != null)
                        MyCard.filled(
                          color: primary,
                          borderRadius: context.brCircular,
                          padding: EdgeInsets.symmetric(
                            horizontal: context.spaceM,
                            vertical: context.spaceS,
                          ),
                          onTap: onTryAgain,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MyIcon(
                                icon: AppIcons.tryAgain,
                                color: colorScheme.onPrimary,
                                size: context.iconS,
                              ),
                              context.horizontalSpace(6),
                              Text(
                                l10n.tryAgain,
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (onShowAttempts != null)
                        MyCard.outlined(
                          borderColor: primary.withValues(alpha: 0.35),
                          borderRadius: context.brCircular,
                          padding: EdgeInsets.symmetric(
                            horizontal: context.spaceM,
                            vertical: context.spaceS,
                          ),
                          onTap: onShowAttempts,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MyIcon(
                                icon: AppIcons.repeat,
                                color: primary,
                                size: context.iconS,
                              ),
                              context.horizontalSpace(6),
                              Text(
                                l10n.quizAttemptsHistory,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _backgroundIconForStatus(QuizAttemptStatus status) {
    return switch (status) {
      QuizAttemptStatus.submitted => AppIcons.doneAll,
      QuizAttemptStatus.timedOut => AppIcons.time,
      QuizAttemptStatus.unknown => AppIcons.help,
    };
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

class _MetaItem extends StatelessWidget {
  final IconData? icon;
  final String label;
  final TextTheme textTheme;
  final ColorScheme colorScheme;

  const _MetaItem({
    this.icon,
    required this.label,
    required this.textTheme,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          MyIcon(
            icon: icon!,
            size: context.iconXs,
            color: colorScheme.onSurfaceVariant,
          ),
        context.horizontalSpace(4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ReadOnlyQuestionCard extends StatelessWidget {
  final int index;
  final int total;
  final QuizReviewItemEntity item;
  final AppLocalizations l10n;
  final TextTheme textTheme;
  final ColorScheme colorScheme;
  final Color successColor;
  final Color dangerColor;

  const _ReadOnlyQuestionCard({
    required this.index,
    required this.total,
    required this.item,
    required this.l10n,
    required this.textTheme,
    required this.colorScheme,
    required this.successColor,
    required this.dangerColor,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = item.isCorrect;
    final statusColor = isCorrect ? successColor : dangerColor;
    final question = item.question;

    return MyCard.bordered(
      color: colorScheme.surfaceContainerLow,
      borderColor: statusColor.withValues(alpha: 0.35),
      borderRadius: context.brXl,
      padding: context.insetsAllL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n.questionProgress(index, total),
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (item.isUnanswered) ...[
                MyCard.filled(
                  color: dangerColor.withValues(alpha: 0.12),
                  borderRadius: context.brCircular,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.spaceS,
                    vertical: context.spaceXxs,
                  ),
                  child: Text(
                    l10n.unanswered,
                    style: textTheme.labelSmall?.copyWith(
                      color: dangerColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                context.horizontalSpace(6),
              ],
              MyIcon(
                icon: isCorrect ? AppIcons.checkCircle : AppIcons.error,
                color: statusColor,
                size: context.iconM,
              ),
            ],
          ),
          context.verticalSpace(8),
          HighlightedMarkupText(
            question.englishMeaning,
            textDirection: TextDirection.ltr,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
              height: 1.35,
            ),
          ),
          context.verticalSpace(12),
          for (int i = 0; i < question.options.length; i++) ...[
            if (i > 0) context.verticalSpace(8),
            _buildOptionRow(
              context,
              question.options[i].idiomId,
              question.options[i].englishText,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionRow(BuildContext context, int optionIdiomId, String text) {
    final isCorrectOption = optionIdiomId == item.question.correctIdiomId;
    final isSelectedOption = optionIdiomId == item.selectedIdiomId;

    Color bgColor = colorScheme.surface;
    Color borderColor = colorScheme.outlineVariant.withValues(alpha: 0.45);
    Color textColor = colorScheme.onSurface;
    IconData? trailingIcon;

    if (isCorrectOption) {
      bgColor = successColor.withValues(alpha: 0.12);
      borderColor = successColor;
      textColor = successColor;
      trailingIcon = AppIcons.checkCircle;
    } else if (isSelectedOption) {
      bgColor = dangerColor.withValues(alpha: 0.12);
      borderColor = dangerColor;
      textColor = dangerColor;
      trailingIcon = AppIcons.error;
    }

    // Read-only card: intentionally provides no onTap so taken answers cannot be edited.
    return MyCard.bordered(
      color: bgColor,
      borderColor: borderColor,
      borderRadius: context.brL,
      padding: context.insetsAllM,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                textDirection: TextDirection.ltr,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: (isCorrectOption || isSelectedOption)
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              context.horizontalSpace(8),
              MyIcon(icon: trailingIcon, color: textColor, size: context.iconS),
            ],
          ],
        ),
      ),
    );
  }
}
