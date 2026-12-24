import 'package:flutter/material.dart';

import '../../../../../core/theme/cube_style.dart';

/// Заокруглений «кубик» з товстим нижнім краєм.
class CubeTile extends StatelessWidget {
  const CubeTile({
    super.key,
    required this.style,
    required this.colors,
    required this.size,
    required this.pressed,
    required this.child,
  });

  final CubeStyle style;
  final CubeColors colors;
  final double size;
  final bool pressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final depth = (size * style.depthFraction).clamp(
      style.minDepth,
      style.maxDepth,
    );
    final visibleDepth = pressed ? depth * style.pressedDepthFraction : depth;
    final radius = BorderRadius.circular(size * style.radiusFraction);

    return AnimatedContainer(
      duration: style.pressDuration,
      // Натиснутий кубик опускається, не змінюючи розміру клітинки.
      margin: EdgeInsets.only(top: depth - visibleDepth),
      padding: EdgeInsets.only(bottom: visibleDepth),
      decoration: BoxDecoration(color: colors.edge, borderRadius: radius),
      child: AnimatedContainer(
        duration: style.pressDuration,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.face,
          borderRadius: radius,
          border: Border.all(color: colors.edge, width: style.borderWidth),
        ),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
