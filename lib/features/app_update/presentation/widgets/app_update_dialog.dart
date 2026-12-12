import 'dart:async';

import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/misc/url_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/dialog_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/app_update/domain/entities/app_update_check_result.dart';
import 'package:idiomer/features/app_update/presentation/widgets/release_notes_card.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/dialogs/my_dialog.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/tiles/my_checkbox_tile.dart';

class AppUpdateDialog extends StatefulWidget {
  final AppUpdateCheckResult checkResult;
  final Future<void> Function(bool suppressed) onSuppressChanged;
  final Future<bool> Function(String url)? onOpenUrl;

  const AppUpdateDialog({
    super.key,
    required this.checkResult,
    required this.onSuppressChanged,
    this.onOpenUrl,
  });

  static bool _isDialogVisible = false;

  static Future<void> show({
    required AppUpdateCheckResult checkResult,
    required Future<void> Function(bool suppressed) onSuppressChanged,
    Future<bool> Function(String url)? onOpenUrl,
  }) async {
    if (_isDialogVisible) return;
    _isDialogVisible = true;
    try {
      await DialogHelper.show(
        child: AppUpdateDialog(
          checkResult: checkResult,
          onSuppressChanged: onSuppressChanged,
          onOpenUrl: onOpenUrl,
        ),
      );
    } finally {
      _isDialogVisible = false;
    }
  }

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool _dontShowAgain = false;
  bool _preferenceSaved = false;

  Future<void> _persistSuppressionIfChecked() async {
    if (_dontShowAgain && !_preferenceSaved) {
      _preferenceSaved = true;
      await widget.onSuppressChanged(true);
    }
  }

  Future<void> _handleDownload() async {
    final l10n = context.l10n;
    await _persistSuppressionIfChecked();

    final opener = widget.onOpenUrl ?? UrlHelper.openUrl;
    final opened = await opener(AppConstants.appUrl);
    if (!mounted) return;

    if (!opened) {
      ToastHelper.show(msg: l10n.couldNotOpenLink, status: ToastStatus.danger);
    }
    Navigator.of(context).pop();
  }

  Future<void> _handleDismiss() async {
    await _persistSuppressionIfChecked();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final release = widget.checkResult.latestRelease;
    final currentVersion = widget.checkResult.currentVersion.formatted;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _dontShowAgain && !_preferenceSaved) {
          _preferenceSaved = true;
          unawaited(widget.onSuppressChanged(true));
        }
      },
      child: MyDialog(
        status: DialogStatus.standard,
        title: l10n.updateAvailableTitle,
        buttonsCanPopAutomatically: false,
        customContent: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: context.spaceL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _VersionSummaryRow(
                currentVersion: currentVersion,
                latestVersion: release.version.formatted,
              ),
              context.verticalSpace(6),
              ReleaseNotesCard(release: release, scrollable: false),
              context.verticalSpace(4),
              MyCheckboxTile(
                value: _dontShowAgain,
                onChanged: (value) => setState(() => _dontShowAgain = value),
                size: context.setSize(20),
                title: l10n.dontShowAgain,
              ),
            ],
          ),
        ),
        primaryButton: DialogButton(
          text: l10n.download,
          prefixIcon: AppIcons.download,
          onPressed: _handleDownload,
        ),
        secondaryButton: DialogButton(
          text: l10n.dismiss,
          onPressed: _handleDismiss,
        ),
      ),
    );
  }
}

class _VersionSummaryRow extends StatelessWidget {
  final String currentVersion;
  final String latestVersion;

  const _VersionSummaryRow({
    required this.currentVersion,
    required this.latestVersion,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyCard.filled(
      color: colorScheme.surfaceContainerLow,
      borderRadius: context.brL,
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceM,
        vertical: context.spaceS,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.currentVersionLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                context.verticalSpace(2),
                Text(
                  currentVersion,
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.spaceM),
            child: MyIcon(
              icon: AppIcons.arrowForward(context),
              size: context.iconS,
              color: colorScheme.primary,
            ),
          ),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.latestVersionLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                context.verticalSpace(2),
                Text(
                  latestVersion,
                  style: textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
