import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/constants/app_assets.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/misc/url_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/bottom_sheet_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_cubit.dart';
import 'package:idiomer/features/app_update/presentation/cubit/app_update_state.dart';
import 'package:idiomer/features/app_update/presentation/widgets/about_update_section.dart';
import 'package:idiomer/features/settings/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:idiomer/shared/widgets/appbars/my_gradient_header.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/images/my_image.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/tiles/my_list_tile.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutPage extends StatefulWidget {
  final Future<String> Function()? appVersionLoader;
  final Future<bool> Function(String url)? onOpenUrl;
  final FeedbackEmailSender? onSendEmail;
  final AppUpdateCubit? appUpdateCubit;

  const AboutPage({
    super.key,
    this.appVersionLoader,
    this.onOpenUrl,
    this.onSendEmail,
    this.appUpdateCubit,
  });

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _appVersion = '';
  AppUpdateCubit? _ownedUpdateCubit;
  AppUpdateCubit? _resolvedUpdateCubit;

  @override
  void initState() {
    super.initState();
    _resolveUpdateCubit();
    unawaited(_loadAppVersion());
  }

  void _resolveUpdateCubit() {
    if (widget.appUpdateCubit != null) {
      _resolvedUpdateCubit = widget.appUpdateCubit;
      return;
    }
    try {
      _resolvedUpdateCubit = context.read<AppUpdateCubit>();
    } catch (_) {
      if (sl.isRegistered<AppUpdateCubit>()) {
        _ownedUpdateCubit = sl<AppUpdateCubit>();
        _resolvedUpdateCubit = _ownedUpdateCubit;
      }
    }
  }

  @override
  void dispose() {
    _ownedUpdateCubit?.close();
    super.dispose();
  }

  Future<void> _loadAppVersion() async {
    try {
      if (widget.appVersionLoader != null) {
        final version = await widget.appVersionLoader!();
        if (!mounted || version.isEmpty) return;
        setState(() => _appVersion = version);
        return;
      }
      await _resolvedUpdateCubit?.loadInstalledVersion();
      final fromCubit = _resolvedUpdateCubit?.state.installedVersion;
      if (fromCubit != null && fromCubit.isNotEmpty) {
        if (!mounted) return;
        setState(() => _appVersion = fromCubit);
        return;
      }
      final version = (await PackageInfo.fromPlatform()).version;
      if (!mounted || version.isEmpty) return;
      setState(() => _appVersion = version);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Failed to load app version: $error');
      }
    }
  }

  Future<void> _openUrl(String url) async {
    final l10n = context.l10n;
    final opener = widget.onOpenUrl ?? UrlHelper.openUrl;
    final success = await opener(url);
    if (!success && mounted) {
      ToastHelper.show(msg: l10n.couldNotOpenLink, status: ToastStatus.danger);
    }
  }

  void _openFeedbackSheet() {
    BottomSheetHelper.show<void>(
      child: FeedbackBottomSheet(onSendEmail: widget.onSendEmail),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: ScrollUnderHeaderColumn(
        headerBuilder: (context, showBottomBorder) => MyGradientHeader(
          title: l10n.aboutIdiomer,
          withLeading: true,
          showBottomBorder: showBottomBorder,
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            context.spaceM,
            context.spaceS,
            context.spaceM,
            context.spaceXl,
          ),
          children: [
            _AboutHeader(version: _appVersion),
            if (_resolvedUpdateCubit != null) ...[
              context.verticalSpace(12),
              BlocBuilder<AppUpdateCubit, AppUpdateState>(
                bloc: _resolvedUpdateCubit,
                builder: (context, updateState) => AboutUpdateSection(
                  state: updateState,
                  onCheckForUpdates: () =>
                      unawaited(_resolvedUpdateCubit!.checkManually()),
                  onDownload: () => unawaited(_openUrl(AppConstants.appUrl)),
                ),
              ),
            ],
            context.verticalSpace(12),
            _AboutActionCard(
              icon: AppIcons.code,
              iconColor: colorScheme.primary,
              title: l10n.sourceCode,
              subtitle: l10n.contributeOnGitHub,
              subtitleColor: colorScheme.primary,
              onTap: () => _openUrl(AppConstants.sourceCodeUrl),
            ),
            context.verticalSpace(10),
            _AboutActionCard(
              icon: AppIcons.file,
              iconColor: extendedColors.info.color,
              title: l10n.privacyPolicy,
              subtitle: l10n.privacyPolicySubtitle,
              onTap: () => _openUrl(AppConstants.privacyPolicyUrl),
            ),
            context.verticalSpace(10),
            _AboutActionCard(
              icon: AppIcons.message,
              iconColor: extendedColors.success.color,
              title: l10n.contactAndFeedback,
              subtitle: l10n.contactAndFeedbackSubtitle,
              onTap: _openFeedbackSheet,
            ),
            context.verticalSpace(10),
            _AboutActionCard(
              icon: AppIcons.receipt,
              iconColor: extendedColors.warning.color,
              title: l10n.openSourceLicenses,
              subtitle: l10n.openSourceLicensesSubtitle,
              onTap: () => context.push(AppRoutes.licenses),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutHeader extends StatelessWidget {
  final String version;

  const _AboutHeader({required this.version});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final primary = colorScheme.primary;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.spaceM,
        vertical: context.spaceL,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          MyImage.asset(
            asset: AppAssets.appIconDark,
            color: primary,
            width: context.setSize(168),
            height: context.setSize(48),
            fit: BoxFit.cover,
          ),
          context.verticalSpace(8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.setSize(280)),
            child: Text(
              l10n.homeSubtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
          if (version.isNotEmpty) ...[
            context.verticalSpace(8),
            Text(
              l10n.appVersion(version),
              textAlign: TextAlign.center,
              style: textTheme.labelMedium?.copyWith(
                color: primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AboutActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final VoidCallback onTap;

  const _AboutActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MyCard.filled(
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: MyListTile(
        leading: IconBadge(icon: icon, color: iconColor),
        title: title,
        subtitle: subtitle,
        subtitleColor: subtitleColor,
        trailingIcon: AppIcons.arrowForward(context),
        borderRadius: context.brXl,
        onTap: onTap,
      ),
    );
  }
}
