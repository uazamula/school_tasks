import 'package:flutter/material.dart';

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
    this.typingSlot,
    this.typedText = '',
    this.highlightSlots = const {},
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

  /// Слот, що зараз набирається з клавіатури, і вже набраний префікс.
  final int? typingSlot;
  final String typedText;

  /// Слоти, підсвічені під час озвучення.
  final Set<int> highlightSlots;

  static const double _hintAlpha = 0.22;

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
        .copyWith(fontSize: uiConfig.slotFontSize);

    double measure(Object? value) => SlotAssemblyContent.measure(
      value,
      measureStyle,
      uiConfig.slotWidthPerCharacter,
    );

    final correctWidths = [
      for (final answer in correctAnswers) measure(answer),
    ];

    final widths = SlotWidths.compute(
      correctWidths: correctWidths,
      shownWidths: [
        for (var i = 0; i < contents.length; i++)
          if (contents[i] != null)
            measure(contents[i])
          else if (showHints)
            correctWidths[i]
          else
            null,
      ],
      mode: uiConfig.slotWidthMode,
      padding: uiConfig.slotHorizontalPadding,
      minWidth: uiConfig.slotMinWidth,
      maxWidth: maxWidth,
    );
    final wrap = Wrap(
      alignment: WrapAlignment.center,
      spacing: uiConfig.slotSpacing,
      runSpacing: uiConfig.slotSpacing,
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

              final highlighted = highlightSlots.contains(i);

              // Підказка і доставлений елемент однакові за змістом,
              // тому відрізняються лише кольором — він плавно змінюється.
              final Object? shown = isOccupied
                  ? contents[i]
                  : (showHints ? correctAnswers[i] : uiConfig.emptySlotText);

              final textStyle =
                  (theme.textTheme.titleLarge ?? const TextStyle()).copyWith(
                    fontSize: uiConfig.slotFontSize,
                    color: highlighted
                        ? colorScheme.onPrimaryContainer
                        : (isOccupied ? brightColor : paleColor),
                  );

              // Набраний з клавіатури префікс яскравий; решта (лише з
              // підказками) блідна, щоб не виказувати зайвого.
              Widget? typingChild;

              if (!isOccupied && i == typingSlot && typedText.isNotEmpty) {
                final full = SlotAssemblyContent.text(correctAnswers[i]);
                final rest = showHints
                    ? full.characters.skip(typedText.characters.length).join()
                    : '';

                typingChild = Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: typedText,
                        style: TextStyle(color: brightColor),
                      ),
                      TextSpan(
                        text: rest,
                        style: TextStyle(color: paleColor),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  softWrap: false,
                );
              }
              return AnimatedScale(
                scale: highlighted ? 1.12 : 1,
                duration: const Duration(milliseconds: 150),
                child: SlotFlash(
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
                        color: highlighted
                            ? colorScheme.primaryContainer
                            : Color.lerp(slotColor, errorColor, flash * 0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedDefaultTextStyle(
                          style: textStyle,
                          duration: const Duration(milliseconds: 200),
                          child:
                              typingChild ?? SlotAssemblyContent.build(shown),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
      ],
    );

    final limit = maxWidth;

    final content = limit == null
        ? wrap
        : ConstrainedBox(
            constraints: BoxConstraints(maxWidth: limit),
            child: wrap,
          );

    // Ширини слотів виміряно без масштабу, тож і текст малюємо без нього.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: content,
    );
  }
}
