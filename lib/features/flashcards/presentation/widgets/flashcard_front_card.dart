import 'package:flutter/material.dart';
import 'package:idiomer/core/constants/app_icons.dart';
import 'package:idiomer/core/utils/extensions/context_extension.dart';
import 'package:idiomer/core/utils/extensions/responsive_values.dart';
import 'package:idiomer/features/idioms/domain/entities/idiom_detail_entity.dart';
import 'package:idiomer/shared/widgets/buttons/my_icon_button.dart';
import 'package:idiomer/shared/widgets/cards/my_card.dart';

class FlashcardFrontCard extends StatelessWidget {
  final IdiomDetailEntity card;
  final bool isSpeaking;
  final VoidCallback? onSpeak;

  const FlashcardFrontCard({
    super.key,
    required this.card,
    this.isSpeaking = false,
    this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return MyCard.filled(
      width: double.infinity,
      height: double.infinity,
      borderRadius: context.brXl,
      padding: EdgeInsets.zero,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: context.insetsAllXl,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Text(
                  card.englishText,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.tapCardToFlip,
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (onSpeak != null)
            PositionedDirectional(
              top: context.spaceL,
              end: context.spaceL,
              child: MyIconButton.solid(
                icon: isSpeaking ? AppIcons.stop : AppIcons.volume,
                backgroundColor: isSpeaking
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest,
                iconColor: isSpeaking
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
                tooltip: isSpeaking ? l10n.stopSpeaking : l10n.listen,
                autoLoading: false,
                onPressed: onSpeak,
              ),
            ),
        ],
      ),
    );
  }
}
