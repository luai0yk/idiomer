import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';

class TtsVoiceSampleCard extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onToggle;

  const TtsVoiceSampleCard({
    super.key,
    required this.isPlaying,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final extendedColors = context.extendedColors;
    final textTheme = context.textTheme;

    return MyCard.filled(
      borderRadius: context.brXl,
      padding: context.insetsAllM,
      onTap: onToggle,
      child: Row(
        children: [
          IconBadge(icon: AppIcons.volume, color: extendedColors.success.color),
          context.horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.voiceSample,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                context.verticalSpace(2),
                Text(
                  l10n.ttsSampleSentence,
                  textDirection: TextDirection.ltr,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          context.horizontalSpace(12),
          MyIconButton.solid(
            icon: isPlaying ? AppIcons.stop : AppIcons.play,
            backgroundColor: isPlaying
                ? extendedColors.danger.color
                : colorScheme.primary,
            iconColor: isPlaying
                ? extendedColors.danger.onColor
                : colorScheme.onPrimary,
            tooltip: isPlaying ? l10n.stop : l10n.voiceSample,
            autoLoading: false,
            onPressed: onToggle,
          ),
        ],
      ),
    );
  }
}
