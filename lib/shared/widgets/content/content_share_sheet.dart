import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:idiomer/core/constants/app_durations.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/formatters/content_share_formatter.dart';
import 'package:idiomer/core/utils/helpers/misc/content_image_saver.dart';
import 'package:idiomer/core/utils/helpers/misc/share_helper.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/widget_capture_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/content/content_share_card.dart';
import 'package:idiomer/shared/widgets/misc/my_icon.dart';
import 'package:idiomer/shared/widgets/misc/my_progress_indicator.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';
import 'package:idiomer/shared/widgets/tiles/my_checkbox_tile.dart';

class ContentShareSheet extends StatefulWidget {
  final ContentDetailEntity content;
  final Animation<double>? animation;
  final Future<void> Function(String text)? onShareText;
  final Future<void> Function(File file)? onShareImage;
  final Future<String?> Function(Uint8List bytes, String fileName)? onSaveImage;

  const ContentShareSheet({
    super.key,
    required this.content,
    this.animation,
    this.onShareText,
    this.onShareImage,
    this.onSaveImage,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required ContentDetailEntity content,
    Future<void> Function(String text)? onShareText,
    Future<void> Function(File file)? onShareImage,
    Future<String?> Function(Uint8List bytes, String fileName)? onSaveImage,
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      transitionDuration: AppDurations.medium,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return ContentShareSheet(
          content: content,
          animation: animation,
          onShareText: onShareText,
          onShareImage: onShareImage,
          onSaveImage: onSaveImage,
        );
      },
    );
  }

  @override
  State<ContentShareSheet> createState() => _ContentShareSheetState();
}

class _ContentShareSheetState extends State<ContentShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  late bool _hideContentTranslation;
  late bool _hideDetailsTranslation;

  @override
  void initState() {
    super.initState();
    final showTranslation = SettingsHelper.readShowTranslation(context);
    _hideContentTranslation = !showTranslation;
    _hideDetailsTranslation = true;
  }

  String get _formattedText => ContentShareFormatter.format(
    widget.content,
    includeContentTranslation: !_hideContentTranslation,
    includeDetailsTranslation: !_hideDetailsTranslation,
  );

  Rect? _sharePositionOrigin(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.isEmpty) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _handleCopy(BuildContext context) async {
    final l10n = context.l10n;
    try {
      await Clipboard.setData(ClipboardData(text: _formattedText));
      if (context.mounted) {
        ToastHelper.show(
          msg: l10n.copiedToClipboard,
          status: ToastStatus.success,
        );
      }
    } catch (_) {
      if (context.mounted) {
        ToastHelper.show(msg: l10n.failedToShare, status: ToastStatus.danger);
      }
    }
  }

  Future<void> _handleSaveImage(BuildContext context) async {
    final l10n = context.l10n;
    try {
      final bytes = await WidgetCaptureHelper.captureToBytes(
        boundaryKey: _cardKey,
      );
      if (bytes == null) {
        if (context.mounted) {
          ToastHelper.show(
            msg: l10n.couldNotSaveImage,
            status: ToastStatus.danger,
          );
        }
        return;
      }

      final fileName = ContentImageSaver.buildFileName(
        widget.content.englishText,
      );
      final savedPath = widget.onSaveImage != null
          ? await widget.onSaveImage!(bytes, fileName)
          : await ContentImageSaver.saveToDownloads(
              bytes: bytes,
              contentText: widget.content.englishText,
            );

      if (savedPath != null && context.mounted) {
        ToastHelper.show(msg: l10n.savedToGalley, status: ToastStatus.success);
      }
    } catch (_) {
      if (context.mounted) {
        ToastHelper.show(
          msg: l10n.couldNotSaveImage,
          status: ToastStatus.danger,
        );
      }
    }
  }

  Future<void> _handleShareImage(BuildContext context) async {
    final l10n = context.l10n;
    final shareOrigin = _sharePositionOrigin(context);
    try {
      final file = await WidgetCaptureHelper.captureToFile(
        boundaryKey: _cardKey,
        filePrefix: 'idiomer_${widget.content.id}',
      );
      if (file == null) {
        if (context.mounted) {
          ToastHelper.show(msg: l10n.failedToShare, status: ToastStatus.danger);
        }
        return;
      }
      if (widget.onShareImage != null) {
        await widget.onShareImage!(file);
      } else {
        await ShareHelper.shareFile(file, sharePositionOrigin: shareOrigin);
      }
    } catch (_) {
      if (context.mounted) {
        ToastHelper.show(msg: l10n.failedToShare, status: ToastStatus.danger);
      }
    }
  }

  Future<void> _handleShareText(BuildContext context) async {
    final l10n = context.l10n;
    final shareOrigin = _sharePositionOrigin(context);
    try {
      final text = _formattedText;
      if (widget.onShareText != null) {
        await widget.onShareText!(text);
      } else {
        await ShareHelper.shareText(text, sharePositionOrigin: shareOrigin);
      }
    } catch (_) {
      if (context.mounted) {
        ToastHelper.show(msg: l10n.failedToShare, status: ToastStatus.danger);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;

    final anim =
        widget.animation ??
        ModalRoute.of(context)?.animation ??
        kAlwaysCompleteAnimation;

    final sheetSlide =
        Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: anim,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: () {},
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.spaceL,
                        vertical: context.spaceM,
                      ),
                      child: ContentShareCard(
                        content: widget.content,
                        boundaryKey: _cardKey,
                        animation: anim,
                        showContentTranslation: !_hideContentTranslation,
                        showDetailsTranslation: !_hideDetailsTranslation,
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: SlideTransition(
                  position: sheetSlide,
                  child: MyBottomSheet(
                    title: l10n.share,
                    hideHandle: false,
                    padding: EdgeInsets.fromLTRB(
                      context.spaceM,
                      context.spaceXs,
                      context.spaceM,
                      context.spaceL,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GridView.count(
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: context.spaceS,
                          crossAxisSpacing: context.spaceS,
                          mainAxisExtent: context.setSize(90),
                          children: [
                            _ShareGridButton(
                              icon: AppIcons.importBackup,
                              label: l10n.saveImage,
                              accentColor: extendedColors.info.color,
                              onTap: () => _handleSaveImage(context),
                            ),
                            _ShareGridButton(
                              icon: AppIcons.copy,
                              label: l10n.copy,
                              accentColor: colorScheme.primary,
                              onTap: () => _handleCopy(context),
                            ),
                            _ShareGridButton(
                              icon: AppIcons.gallery,
                              label: l10n.shareImage,
                              accentColor: colorScheme.tertiary,
                              onTap: () => _handleShareImage(context),
                            ),
                            _ShareGridButton(
                              icon: AppIcons.text,
                              label: l10n.shareText,
                              accentColor: colorScheme.secondary,
                              onTap: () => _handleShareText(context),
                            ),
                          ],
                        ),
                        context.verticalSpace(12),
                        MyCard.filled(
                          borderRadius: context.brXl,
                          padding: EdgeInsets.zero,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MyCheckboxTile(
                                title: l10n.hideContentTranslation,
                                value: _hideContentTranslation,
                                size: context.setSize(20),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (value) => setState(
                                  () => _hideContentTranslation = value,
                                ),
                              ),
                              Divider(
                                height: 1,
                                thickness: 0.5,
                                indent: context.spaceM,
                                endIndent: context.spaceM,
                                color: colorScheme.outlineVariant.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                              MyCheckboxTile(
                                title: l10n.hideDetailsTranslation,
                                value: _hideDetailsTranslation,
                                size: context.setSize(20),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (value) => setState(
                                  () => _hideDetailsTranslation = value,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareGridButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final Future<void> Function() onTap;

  const _ShareGridButton({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_ShareGridButton> createState() => _ShareGridButtonState();
}

class _ShareGridButtonState extends State<_ShareGridButton> {
  bool _isLoading = false;

  Future<void> _handleTap() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllS,
      onTap: _isLoading ? null : _handleTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: context.setSize(34),
            height: context.setSize(34),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: _isLoading
                  ? MyProgressIndicator(
                      size: context.iconS,
                      color: widget.accentColor,
                      strokeWidth: context.setSize(2.2),
                    )
                  : MyIcon(
                      icon: widget.icon,
                      size: context.iconS,
                      color: widget.accentColor,
                    ),
            ),
          ),
          context.verticalSpace(8),
          Text(
            widget.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
