import 'package:flutter/material.dart';

import 'bubble_geometry.dart';

class FallingOptionBubble extends StatelessWidget {
  const FallingOptionBubble({
    super.key,
    required this.text,
    required this.color,
    required this.onTap,
    this.onPointerDown,
    this.size = 48,
    this.width,
    this.fontSizeFactor = 1.5,
    this.textScaler,
  });

  // поле
  /// null: системний масштаб тексту.
  final TextScaler? textScaler;

  /// Висота бульбашки (і діаметр, якщо [width] не задано).
  final double size;

  /// Ширина. null — дорівнює [size], тобто коло. Більша ширина дає «стадіон».
  final double? width;

  final String text;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onPointerDown;
  final double fontSizeFactor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bubbleWidth = width ?? size;
    // Розтягнутій бульбашці потрібен більший горизонтальний відступ.
    final inset =
        size * (bubbleWidth > size ? BubbleWidths.paddingFactor : 0.03);

    return Listener(
      onPointerDown: (_) => onPointerDown?.call(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: bubbleWidth,
          height: size,
          decoration: BoxDecoration(
            color: color,
            // Радіус у пів висоти: коло, якщо ширина дорівнює висоті.
            borderRadius: BorderRadius.circular(size / 2),
            border: Border.all(
              color: Color.lerp(color, Colors.white, 0.55)!,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: inset,
            vertical: size * 0.03,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              textScaler: textScaler,
              style: textStyleOf(theme, fontSizeFactor),
            ),
          ),
        ),
      ),
    );
  }

  /// Стиль тексту бульбашки: спільний для малювання й вимірювання ширини.
  static TextStyle textStyleOf(ThemeData theme, double fontSizeFactor) {
    final base = theme.textTheme.titleMedium;

    return (base ?? const TextStyle()).copyWith(
      fontSize: (base?.fontSize ?? 16) * fontSizeFactor,
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );
  }
}
