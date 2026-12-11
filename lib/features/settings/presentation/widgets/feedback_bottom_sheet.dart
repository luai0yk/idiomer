import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_constants.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/misc/url_helper.dart';
import 'package:idiomer/core/utils/helpers/ui/toast_helper.dart';
import 'package:idiomer/shared/widgets/input/my_text_field.dart';
import 'package:idiomer/shared/widgets/misc/my_toast.dart';
import 'package:idiomer/shared/widgets/sheets/my_bottom_sheet.dart';

typedef FeedbackEmailSender =
    Future<bool> Function({
      required String email,
      String? subject,
      String? body,
    });

/// Bottom sheet allowing the user to compose and send feedback via email.
class FeedbackBottomSheet extends StatefulWidget {
  final FeedbackEmailSender? onSendEmail;

  const FeedbackBottomSheet({super.key, this.onSendEmail});

  @override
  State<FeedbackBottomSheet> createState() => _FeedbackBottomSheetState();
}

class _FeedbackBottomSheetState extends State<FeedbackBottomSheet> {
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _handleSendFeedback() async {
    final l10n = context.l10n;
    final feedbackText = _feedbackController.text.trim();
    final sendEmail = widget.onSendEmail ?? UrlHelper.sendEmail;

    final success = await sendEmail(
      email: AppConstants.feedbackEmail,
      subject: '${l10n.appName} - ${l10n.contactAndFeedback}',
      body: feedbackText.isNotEmpty ? feedbackText : null,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop();
      return;
    }

    ToastHelper.show(msg: l10n.couldNotOpenEmail, status: ToastStatus.danger);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyBottomSheet(
      title: l10n.contactAndFeedback,
      statusIcon: AppIcons.message,
      buttonsCanPopAutomatically: false,
      primaryButton: SheetButton(
        text: l10n.sendEmail,
        onPressed: _handleSendFeedback,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.contactFeedbackNotice,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          context.verticalSpace(20),
          MyTextField(
            controller: _feedbackController,
            autofocus: true,
            maxLines: 4,
            labelText: l10n.feedbackMessage,
            hintText: l10n.feedbackHint,
          ),
        ],
      ),
    );
  }
}
