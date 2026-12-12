import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:idiomer/app/di/injection.dart';
import 'package:idiomer/app/routes/app_routes.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/features/content/domain/entities/content_detail_entity.dart';
import 'package:idiomer/features/content/domain/usecases/watch_content_detail_usecase.dart';
import 'package:idiomer/features/settings/domain/entities/app_settings.dart';
import 'package:idiomer/shared/widgets/content/content_share_sheet.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';

/// Opens either [ContentDetailPage] or [ContentShareSheet] based on user settings.
class ContentTapHelper {
  ContentTapHelper._();

  static Future<void> handleContentTap(
    BuildContext context, {
    required int contentId,
    ContentDetailEntity? detail,
  }) async {
    final action = SettingsHelper.readContentTapAction(context);
    if (action == ContentTapAction.details) {
      context.push(AppRoutes.contentDetailPath(contentId), extra: detail);
      return;
    }

    final resolved =
        detail ?? await sl<WatchContentDetailUseCase>()(contentId).first;
    if (!context.mounted) return;
    if (resolved == null) {
      ToastHelper.show(
        msg: context.l10n.entryNotFound,
        status: ToastStatus.warning,
      );
      return;
    }
    await ContentShareSheet.show(context: context, content: resolved);
  }
}
