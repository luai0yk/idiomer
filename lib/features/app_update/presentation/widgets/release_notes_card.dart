import 'package:flutter/material.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/app_update/domain/entities/app_release_info.dart';
import 'package:idiomer/features/app_update/presentation/helpers/release_notes_formatter.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

class ReleaseNotesCard extends StatelessWidget {
  final AppReleaseInfo release;
  final double? maxHeight;
  final bool scrollable;

  const ReleaseNotesCard({
    super.key,
    required this.release,
    this.maxHeight = 155,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    final formattedNotes = ReleaseNotesFormatter.formatForLocale(
      release.releaseNotes,
      isArabic: isArabic,
    );
    final notesText = formattedNotes.isNotEmpty
        ? formattedNotes
        : l10n.noReleaseNotes;

    final textWidget = Text(
      notesText,
      textAlign: TextAlign.start,
      style: textTheme.bodySmall?.copyWith(
        color: colorScheme.onSurfaceVariant,
        height: 1.45,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.releaseNotes,
          textAlign: TextAlign.start,
          style: textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        context.verticalSpace(6),
        MyCard.bordered(
          color: colorScheme.surfaceContainerLow,
          borderRadius: context.brL,
          padding: context.insetsAllM,
          constraints: scrollable && maxHeight != null
              ? BoxConstraints(maxHeight: context.setSize(maxHeight!))
              : null,
          child: scrollable
              ? SingleChildScrollView(child: textWidget)
              : textWidget,
        ),
      ],
    );
  }
}
