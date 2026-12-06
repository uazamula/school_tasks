import 'package:flutter/material.dart';

import 'package:school_tasks/core/theme/app_spacing.dart';
import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_assembly_content.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_flash.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_widths.dart';

class SlotAssemblySlots extends StatelessWidget {
  const SlotAssemblySlots({
    super.key,
    required this.contents,
    required this.correctAnswers,
    required this.slotKeys,
    required this.uiConfig,
    this.dragEnabled = false,
    this.onOptionDropped,
    this.showHints = false,
    this.flashSlots = const {},
    this.flashToken = 0,
    this.maxWidth,
  });

  /// Поточний вміст слотів (null — слот порожній).
  final List<Object?> contents;

  /// Правильний вміст кожного слота: підказка і база для ширини.
  final List<Object?> correctAnswers;

  final List<GlobalKey> slotKeys;
  final SlotAssemblyUiConfig uiConfig;
  final bool dragEnabled;
  final void Function(int optionIndex, int slotIndex)? onOptionDropped;

  /// Чи показувати підказки блідим кольором у порожніх слотах.
  final bool showHints;

  /// Слоти, що блимають червоним на зміну [flashToken] (хибна спроба).
  final Set<int> flashSlots;

  /// Зміна значення запускає блимання слотів з [flashSlots].
  final int flashToken;

  /// Найбільша ширина слота й рядка слотів. null — без обмеження.
  final double? maxWidth;

  static const double _hintAlpha = 0.22;
  static const double _fontSize = 38;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final slotColor = Color.alphaBlend(
      theme.brightness == Brightness.light
          ? Colors.black.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.08),
      colorScheme.surface,
    );

    final brightColor =
        theme.textTheme.titleLarge?.color ?? colorScheme.onSurface;
    final paleColor = colorScheme.onSurface.withValues(alpha: _hintAlpha);
    final errorColor = colorScheme.error;

    final measureStyle = (theme.textTheme.titleLarge ?? const TextStyle())
        .copyWith(fontSize: _fontSize);

    final isGrowing = uiConfig.slotWidthMode == SlotWidthMode.growing;

    final widths = SlotWidths.compute(
      correctWeights: [
        for (final answer in correctAnswers) SlotAssemblyContent.weight(answer),
      ],
      // Вимірювання потрібне лише для growing.
      shownTextWidths: [
        for (var i = 0; i < contents.length; i++)
          if (!isGrowing)
            null
          else if (contents[i] != null)
            _measure(context, contents[i], measureStyle)
          else if (showHints)
            _measure(context, correctAnswers[i], measureStyle)
          else
            null,
      ],
      mode: uiConfig.slotWidthMode,
      widthPerChar: uiConfig.slotWidthPerCharacter,
      maxWidth: maxWidth,
    );
    final wrap = Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < contents.length; i++)
          DragTarget<int>(
            onWillAcceptWithDetails: (details) {
              return dragEnabled && contents[i] == null;
            },
            onAcceptWithDetails: (details) {
              onOptionDropped?.call(details.data, i);
            },
            builder: (context, candidateData, rejectedData) {
              final isOccupied = contents[i] != null;

              // Підказка і доставлений елемент однакові за змістом,
              // тому відрізняються лише кольором — він плавно змінюється.
              final Object? shown = isOccupied
                  ? contents[i]
                  : (showHints ? correctAnswers[i] : uiConfig.emptySlotText);

              final textStyle =
                  (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                    fontSize: _fontSize,
                    color: isOccupied ? brightColor : paleColor,
                  );

              return SlotFlash(
                token: flashToken,
                active: flashSlots.contains(i),
                builder: (_, flash) {
                  return Container(
                    key: slotKeys[i],
                    // Ширина й висота точні: слоти однакової висоти не
                    // зсуваються по вертикалі, а Wrap їх не розтягує.
                    constraints: BoxConstraints.tightFor(
                      width: widths[i],
                      height: uiConfig.slotHeight,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      // Спалах не повністю червоний, щоб текст лишався читабельним.
                      color: Color.lerp(slotColor, errorColor, flash * 0.6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        style: textStyle,
                        duration: const Duration(milliseconds: 200),
                        child: SlotAssemblyContent.build(shown),
                      ),
                    ),
                  );
                },
              );
            },
          ),
      ],
    );

    final limit = maxWidth;

    // Обмеження ширини змушує Wrap переносити слоти, навіть коли батько
    // (FittedBox, UnconstrainedBox) не обмежує ширину.
    return limit == null
        ? wrap
        : ConstrainedBox(
            constraints: BoxConstraints(maxWidth: limit),
            child: wrap,
          );
  }

  /// Ширина тексту вмісту в пікселях тим самим стилем, що й у слоті.
  static double _measure(BuildContext context, Object? value, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: SlotAssemblyContent.text(value), style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();

    final width = painter.width;
    painter.dispose();

    return width;
  }
}
