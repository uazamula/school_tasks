import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';

/// Вміст варіантів і слотів: текст, умовна довжина, віджет.
///
/// Єдина точка, яку треба розширити для нових видів вмісту
/// (зображення тощо): геометрія слотів і бульбашок працює з
/// числами, а не з типом вмісту.
abstract final class SlotAssemblyContent {
  /// Текст вмісту для показу.
  static String text(Object? value) {
    if (value == null) return '';
    if (value is TextContent) return value.text;
    if (value is EmojiContent) return value.emoji;

    return value.toString();
  }

  /// Умовна довжина вмісту в «символах»: підрядкові цифри 0.5,
  /// решта тексту 1; емодзі та інший вміст — 1; null — 0.
  static double weight(Object? value) {
    if (value == null) return 0;
    if (value is TextContent || value is String) return textWeight(text(value));

    return 1;
  }

  static double textWeight(String text) {
    return text.runes.fold<double>(0, (length, rune) {
      final isSubscriptDigit = rune >= 0x2080 && rune <= 0x2089;
      return length + (isSubscriptDigit ? 0.5 : 1.0);
    });
  }

  /// Віджет вмісту в слоті. Стиль приходить із DefaultTextStyle.
  static Widget build(Object? value) {
    return Text(text(value), maxLines: 1, softWrap: false);
  }

  /// Ширина вмісту в пікселях. Текст вимірюється реально, решта вмісту
  /// оцінюється за вагою й [fallbackWidthPerChar].
  static double measure(
    Object? value,
    TextStyle style,
    double fallbackWidthPerChar,
  ) {
    if (value is! TextContent && value is! EmojiContent && value is! String) {
      return weight(value) * fallbackWidthPerChar;
    }

    final painter = TextPainter(
      text: TextSpan(text: text(value), style: style),
      textDirection: TextDirection.ltr,
      // Масштаб шрифту системи не впливає на слоти.
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();

    final width = painter.width;
    painter.dispose();

    return width;
  }
}
