import 'dart:math';

import '../../../domain/task_data/slot_assembly_ui_config.dart';

/// Ширини слотів за виміряною шириною вмісту. Чиста логіка.
abstract final class SlotWidths {
  /// Ширина кожного слота.
  ///
  /// [correctWidths] — виміряна ширина правильної відповіді кожного слота;
  /// [shownWidths] — ширина того, що слот показує зараз (null — порожній);
  /// потрібна лише для growing. Слот не вужчий за [minWidth] і не ширший
  /// за [maxWidth].
  static List<double> compute({
    required List<double> correctWidths,
    required List<double?> shownWidths,
    required SlotWidthMode mode,
    required double padding,
    required double minWidth,
    double? maxWidth,
  }) {
    final count = correctWidths.length;

    double slot(double content) {
      final width = max(minWidth, content + 2 * padding);
      return maxWidth == null ? width : min(width, maxWidth);
    }

    final average = count == 0
        ? 0.0
        : correctWidths.reduce((a, b) => a + b) / count;

    switch (mode) {
      case SlotWidthMode.average:
        return List.filled(count, slot(average));

      case SlotWidthMode.perCorrectAnswer:
        return [for (final width in correctWidths) slot(width)];

      case SlotWidthMode.growing:
        // Порожній слот має початкову (середню) ширину, заповнений
        // підлаштовується під свій вміст.
        return [
          for (var i = 0; i < count; i++)
            slot((i < shownWidths.length ? shownWidths[i] : null) ?? average),
        ];
    }
  }
}

/// Розміри тексту й слота. Чиста логіка.
class SlotMetrics {
  const SlotMetrics({
    required this.fontSize,
    required this.height,
    required this.minWidth,
    required this.widthPerCharacter,
  });

  factory SlotMetrics.resolve(
    SlotAssemblyUiConfig config, {
    required double bubbleFontSize,
  }) {
    if (!config.slotMatchesBubble) {
      return SlotMetrics(
        fontSize: config.slotFontSize,
        height: config.slotHeight,
        minWidth: config.slotMinWidth,
        widthPerCharacter: config.slotWidthPerCharacter,
      );
    }

    return SlotMetrics(
      fontSize: bubbleFontSize,
      height: bubbleFontSize * 1.5,
      minWidth: bubbleFontSize * 0.75,
      widthPerCharacter: bubbleFontSize * 0.7,
    );
  }

  final double fontSize;
  final double height;
  final double minWidth;
  final double widthPerCharacter;
}
