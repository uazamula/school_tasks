import 'dart:math';

import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';

/// Ширини слотів. Чиста логіка.
abstract final class SlotWidths {
  /// Найменша «вага» слота в режимі average та для порожнього слота.
  static const double minChars = 2;

  /// Горизонтальний відступ навколо тексту в режимі growing.
  static const double growingPadding = 2;

  /// Ширина кожного слота.
  ///
  /// [correctWeights] — вага правильної відповіді кожного слота;
  /// [shownTextWidths] — виміряна ширина тексту, який слот показує
  /// (null — слот порожній); потрібна лише для growing.
  /// Усі режими обмежуються [maxWidth].
  static List<double> compute({
    required List<double> correctWeights,
    required List<double?> shownTextWidths,
    required SlotWidthMode mode,
    required double widthPerChar,
    double? maxWidth,
  }) {
    final count = correctWeights.length;

    double cap(double width) => maxWidth == null ? width : min(width, maxWidth);

    final average = count == 0
        ? 0.0
        : correctWeights.reduce((a, b) => a + b) / count;
    final initial = cap(max(minChars, average) * widthPerChar);

    switch (mode) {
      case SlotWidthMode.average:
        return List.filled(count, initial);

      case SlotWidthMode.perCorrectAnswer:
        return [for (final w in correctWeights) cap(w * widthPerChar)];

      case SlotWidthMode.growing:
        return [
          for (var i = 0; i < count; i++)
            (i < shownTextWidths.length ? shownTextWidths[i] : null) == null
                ? initial
                : cap(shownTextWidths[i]! + 2 * growingPadding),
        ];
    }
  }
}
