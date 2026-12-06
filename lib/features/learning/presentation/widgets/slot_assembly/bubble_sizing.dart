import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_option_bubble.dart';

/// Вимірювання тексту бульбашок (частина, що потребує Flutter).
/// Формули ширини й рядів живуть у [BubbleWidths] та [BubbleRowPacker].
abstract final class BubbleSizing {
  /// Ширина кожного тексту в один рядок тим самим стилем і масштабом
  /// шрифту, що й у бульбашці.
  static List<double> measureTexts(
    BuildContext context,
    List<String> texts,
    double fontSizeFactor,
  ) {
    final style = FallingOptionBubble.textStyleOf(
      Theme.of(context),
      fontSizeFactor,
    );
    final scaler = MediaQuery.textScalerOf(context);

    return [
      for (final text in texts)
        () {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
            maxLines: 1,
          )..layout();

          final width = painter.width;
          painter.dispose();

          return width;
        }(),
    ];
  }
}
