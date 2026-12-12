import 'package:flutter/material.dart';
import 'package:idiomer/app/l10n/app_localizations.dart';
import 'package:idiomer/app/theme/extended_colors.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_failure.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_state.dart';
import 'package:idiomer/features/app_update/presentation/widgets/release_notes_card.dart';
import 'package:idiomer/shared/widgets/buttons/my_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_indicator.dart';

class AboutUpdateSection extends StatelessWidget {
  final AppUpdateState state;
  final VoidCallback onCheckForUpdates;
  final VoidCallback onDownload;

  const AboutUpdateSection({
    super.key,
    required this.state,
    required this.onCheckForUpdates,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final visual = _resolveStatusVisual(l10n, colorScheme, extendedColors);
    final release = state.latestRelease;

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconBadge(icon: visual.icon, color: visual.color),
              context.horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appUpdates,
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    context.verticalSpace(2),
                    Row(
                      children: [
                        if (state.isChecking) ...[
                          MyProgressIndicator(
                            size: context.iconXs,
                            strokeWidth: context.setSize(2),
                            color: visual.color,
                          ),
                          context.horizontalSpace(6),
                        ],
                        Expanded(
                          child: Text(
                            visual.message,
                            textAlign: TextAlign.start,
                            style: textTheme.bodySmall?.copyWith(
                              color: visual.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              context.horizontalSpace(4),
              MyButton.text(
                text: l10n.check,
                height: context.setSize(36),
                padding: EdgeInsets.symmetric(horizontal: context.spaceS),
                fontSize: textTheme.labelLarge?.fontSize,
                isDisabled: state.isChecking,
                autoLoading: false,
                onPressed: state.isChecking ? null : onCheckForUpdates,
              ),
            ],
          ),
          if (state.isUpdateAvailable && release != null) ...[
            context.verticalSpace(12),
            ReleaseNotesCard(release: release, maxHeight: 140),
            context.verticalSpace(12),
            MyButton.primary(
              text: l10n.download,
              prefixIcon: AppIcons.download,
              height: context.setSize(46),
              autoLoading: false,
              onPressed: onDownload,
            ),
          ],
        ],
      ),
    );
  }

  _StatusVisual _resolveStatusVisual(
    AppLocalizations l10n,
    ColorScheme colorScheme,
    ExtendedColors extendedColors,
  ) {
    final successColor = extendedColors.success.color;
    final infoColor = extendedColors.info.color;
    final dangerColor = extendedColors.danger.color;

    return switch (state.status) {
      AppUpdateStatus.initial => _StatusVisual(
        icon: AppIcons.tryAgain,
        color: colorScheme.primary,
        message: l10n.tapToCheckForUpdates,
      ),
      AppUpdateStatus.checking => _StatusVisual(
        icon: AppIcons.tryAgain,
        color: colorScheme.primary,
        message: l10n.checkingForUpdates,
      ),
      AppUpdateStatus.updateAvailable => _StatusVisual(
        icon: AppIcons.download,
        color: infoColor,
        message: l10n.updateAvailableStatus(
          state.latestRelease?.version.formatted ?? '',
        ),
      ),
      AppUpdateStatus.upToDate => _StatusVisual(
        icon: AppIcons.checkCircle,
        color: successColor,
        message: l10n.alreadyUpToDate,
      ),
      AppUpdateStatus.failure => _StatusVisual(
        icon: AppIcons.error,
        color: dangerColor,
        message: _failureMessage(l10n, state.failureType),
      ),
    };
  }

  String _failureMessage(
    AppLocalizations l10n,
    AppUpdateFailureType? failureType,
  ) {
    return switch (failureType) {
      AppUpdateFailureType.network => l10n.updateCheckNetworkFailed,
      AppUpdateFailureType.noReleaseFound => l10n.updateCheckNoReleaseFound,
      AppUpdateFailureType.invalidReleaseTag ||
      AppUpdateFailureType.invalidResponse => l10n.updateCheckInvalidRelease,
      AppUpdateFailureType.unavailable ||
      AppUpdateFailureType.versionLoadFailed ||
      null => l10n.updateCheckFailed,
    };
  }
}

class _StatusVisual {
  final IconData icon;
  final Color color;
  final String message;

  const _StatusVisual({
    required this.icon,
    required this.color,
    required this.message,
  });
}
