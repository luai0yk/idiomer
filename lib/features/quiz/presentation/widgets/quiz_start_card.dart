import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';

/// Hero action card on [QuizOverviewPage] to launch a random or custom quiz.
class QuizStartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onStartRandomQuiz;
  final VoidCallback onCustomQuiz;

  const QuizStartCard({
    super.key,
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
                    MyCard.outlined(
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
