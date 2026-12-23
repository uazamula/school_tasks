import 'package:flutter/material.dart';

import '../../../domain/topic/learning_node_style.dart';

extension TileToneColors on TileTone {
  Color get _base => switch (this) {
    TileTone.blue => const Color(0xFF2196F3),
    TileTone.green => const Color(0xFF4CAF50),
    TileTone.orange => const Color(0xFFFF9800),
    TileTone.purple => const Color(0xFF9C27B0),
    TileTone.pink => const Color(0xFFE91E63),
    TileTone.teal => const Color(0xFF009688),
  };

  /// Тон поверх кольору поверхні: працює в обох темах.
  Color background(ColorScheme colors, {required double strength}) =>
      Color.alphaBlend(_base.withValues(alpha: strength), colors.surface);
}
