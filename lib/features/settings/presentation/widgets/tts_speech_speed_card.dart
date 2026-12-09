import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_size.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/core/utils/helpers/settings_helper.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';
import 'package:idiomer/shared/widgets/misc/icon_badge.dart';

class TtsSpeechSpeedCard extends StatelessWidget {
  final double speechRate;
  final ValueChanged<double> onChanged;

  const TtsSpeechSpeedCard({
    super.key,
    required this.speechRate,
    required this.onChanged,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: AppIcons.speed,
                color: extendedColors.warning.color,
              ),
              context.horizontalSpace(12),
              Expanded(
                child: Text(
                  l10n.speechSpeed,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              MyCard.filled(
                color: colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: context.brCircular,
                padding: EdgeInsets.symmetric(
                  horizontal: context.spaceM,
                  vertical: context.spaceXs,
                ),
                child: Text(
                  SettingsHelper.formatSpeechRate(speechRate),
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          context.verticalSpace(8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: context.setSize(10),
              trackShape: const RoundedRectSliderTrackShape(),
              thumbShape: RoundSliderThumbShape(
                enabledThumbRadius: context.setSize(12),
              ),
              overlayShape: RoundSliderOverlayShape(
                overlayRadius: context.setSize(10),
              ),
              activeTrackColor: colorScheme.primary,
              inactiveTrackColor: colorScheme.surfaceContainerHighest,
              activeTickMarkColor: colorScheme.onPrimary.withValues(
                alpha: 0.45,
              ),
              inactiveTickMarkColor: colorScheme.onSurfaceVariant.withValues(
                alpha: 0.35,
              ),
              thumbColor: colorScheme.primary,
            ),
            child: Slider(
              value: speechRate.clamp(0.25, 1.0),
              min: 0.25,
              max: 1.0,
              divisions: 15,
              onChanged: onChanged,
            ),
          ),
          Padding(
            padding: context.insetsHorizontalS,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final label in const ['0.5x', '1.0x', '1.5x', '2.0x'])
                  Text(
                    label,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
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
