import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/db_setup/domain/entities/db_setup_progress.dart';
import 'package:idiomer/features/db_setup/presentation/cubit/db_setup_state.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_bar.dart';
import 'package:idiomer/shared/widgets/misc/my_stepper.dart';

/// Clean multi-stage database setup progress section with an open horizontal
/// stepper and a minimal status card showing stage, progress bar, and transfer size.
class DbSetupProgressSection extends StatelessWidget {
  final DbSetupState state;

  const DbSetupProgressSection({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final l10n = context.l10n;
    final primary = colorScheme.primary;

    final progress = state.progress;
    final hasDeterminateProgress =
        progress != null &&
        (state.stage == DbSetupStage.downloading ||
            state.stage == DbSetupStage.extracting ||
            state.stage == DbSetupStage.ready);

    final steps = [
      MyStep(icon: AppIcons.search, title: l10n.check),
      MyStep(icon: AppIcons.cloudImport, title: l10n.download),
      MyStep(icon: AppIcons.archive, title: l10n.extract),
      MyStep(icon: AppIcons.checkCircle, title: l10n.verify),
    ];

    final showByteProgress =
        state.stage == DbSetupStage.downloading && state.totalBytes > 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MyStepper(
          activeStep: _activeStepIndex(state.stage),
          steps: steps,
          stepRadius: context.setSize(30),
          animationDuration: AppDurations.medium,
        ),
        context.verticalSpace(24),
        MyCard.outlined(
          color: colorScheme.surfaceContainerLow,
          borderColor: colorScheme.outlineVariant.withValues(alpha: 0.45),
          borderRadius: context.brXl,
          padding: context.insetsAllL,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _stageLabel(state.stage, l10n),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (hasDeterminateProgress) ...[
                    context.horizontalSpace(8),
                    Text(
                      '${(progress.clamp(0.0, 1.0) * 100).round()}%',
                      style: textTheme.titleSmall?.copyWith(
                        color: primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              context.verticalSpace(12),
              MyProgressBar(
                value: hasDeterminateProgress ? progress : null,
                height: context.setSize(8),
                color: primary,
                backgroundColor: primary.withValues(alpha: 0.12),
              ),
              if (showByteProgress) ...[
                context.verticalSpace(8),
                Text(
                  '${_formatMegabytes(state.receivedBytes)} / ${_formatMegabytes(state.totalBytes)}',
                  textAlign: TextAlign.end,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  int _activeStepIndex(DbSetupStage stage) {
    return switch (stage) {
      DbSetupStage.checking => 0,
      DbSetupStage.downloading => 1,
      DbSetupStage.extracting => 2,
      DbSetupStage.verifying => 3,
      DbSetupStage.ready => 4,
      DbSetupStage.error => 0,
    };
  }

  String _stageLabel(DbSetupStage stage, AppLocalizations l10n) {
    return switch (stage) {
      DbSetupStage.checking => l10n.dbChecking,
      DbSetupStage.downloading => l10n.dbDownloading,
      DbSetupStage.extracting => l10n.dbExtracting,
      DbSetupStage.verifying => l10n.dbVerifying,
      DbSetupStage.ready => l10n.ready,
      DbSetupStage.error => l10n.setupFailed,
    };
  }

  String _formatMegabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(2)} MB';
  }
}
