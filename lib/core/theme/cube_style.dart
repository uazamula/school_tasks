import 'package:flutter/material.dart';

/// Кольори одного стану кубика.
class CubeColors {
  const CubeColors({
    required this.face,
    required this.edge,
    required this.content,
  });

  final Color face;

  /// Нижній край і м'яка рамка.
  final Color edge;
  final Color content;
}

/// Вигляд «кубиків»: усі параметри зібрані тут.
@immutable
class CubeStyle extends ThemeExtension<CubeStyle> {
  const CubeStyle({
    this.spacing = 5,
    this.radiusFraction = 0.2,
    this.depthFraction = 0.08,
    this.minDepth = 2,
    this.maxDepth = 6,
    this.pressedDepthFraction = 0.4,
    this.borderWidth = 1.5,
    this.letterScale = 0.62,
    this.letterWeight = FontWeight.w900,
    this.fontFamily,
    this.pressDuration = const Duration(milliseconds: 90),
    this.normal = const CubeColors(
      face: Color(0xFFFFFFFF),
      edge: Color(0xFFE3D3B8),
      content: Color(0xFF2B2B2B),
    ),
    this.selected = const CubeColors(
      face: Color(0xFFFFE9A8),
      edge: Color(0xFFE0A526),
      content: Color(0xFF2B2B2B),
    ),
    this.correct = const CubeColors(
      face: Color(0xFFA5D6A7),
      edge: Color(0xFF43A047),
      content: Color(0xFF1B3A1D),
    ),
    this.incorrect = const CubeColors(
      face: Color(0xFFF7B5AE),
      edge: Color(0xFFD9635B),
      content: Color(0xFF4A1612),
    ),
    this.audio = const CubeColors(
      face: Color(0xFFFF9F43),
      edge: Color(0xFFD9731A),
      content: Color(0xFFFFFFFF),
    ),
    this.audioPlaying = const CubeColors(
      face: Color(0xFF4FC3F7),
      edge: Color(0xFF2289BA),
      content: Color(0xFFFFFFFF),
    ),
  });

  final double spacing;

  /// Частки від розміру клітинки.
  final double radiusFraction;
  final double depthFraction;

  final double minDepth;
  final double maxDepth;

  /// Яка частина краю лишається в натиснутого кубика.
  final double pressedDepthFraction;

  final double borderWidth;
  final double letterScale;
  final FontWeight letterWeight;
  final String? fontFamily;
  final Duration pressDuration;

  final CubeColors normal;
  final CubeColors selected;
  final CubeColors correct;
  final CubeColors incorrect;

  /// Кнопка відтворення: у спокої та під час звучання.
  final CubeColors audio;
  final CubeColors audioPlaying;

  @override
  CubeStyle copyWith() => this;

  @override
  CubeStyle lerp(covariant CubeStyle? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
