import 'package:flutter/material.dart';

/// Іконка на круглій кнопці дитячого режиму.
enum KidsButtonIcon { back, next, finish }

/// Кругла кнопка з товстою білою іконкою для дитячого режиму.
class KidsRoundButton extends StatelessWidget {
  const KidsRoundButton({
    super.key,
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
    this.size = 48,
  });

  /// Кольори за змістом: вихід теплий, рух уперед зелений.
  static final Color exitColor = Colors.orange.shade700;
  static final Color forwardColor = Colors.green.shade600;

  final KidsButtonIcon icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        elevation: 3,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: size,
            child: Padding(
              padding: EdgeInsets.all(size * 0.22),
              child: CustomPaint(
                painter: _KidsIconPainter(icon: icon, color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Товста стрілка «Вийти» без фону: розміром і кольором як звичайна іконка.
class KidsBackButton extends StatelessWidget {
  const KidsBackButton({
    super.key,
    required this.onPressed,
    this.iconSize = 32,
  });

  final VoidCallback onPressed;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Вийти',
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onPressed,
          radius: 28,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: SizedBox.square(
                dimension: iconSize,
                child: CustomPaint(
                  painter: _KidsIconPainter(
                    icon: KidsButtonIcon.back,
                    color: Theme.of(context).colorScheme.primary,
                    strokeFactor: 0.14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Малює іконку товстими лініями із заокругленими кінцями.
class _KidsIconPainter extends CustomPainter {
  const _KidsIconPainter({
    required this.icon,
    required this.color,
    this.strokeFactor = 0.18,
  });

  final KidsButtonIcon icon;
  final Color color;

  /// Товщина лінії в частках розміру іконки.
  final double strokeFactor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * strokeFactor;

    // Точки задані в частках розміру; для «назад» дзеркалимо по горизонталі.
    final mirror = icon == KidsButtonIcon.back;

    Offset p(double x, double y) =>
        Offset((mirror ? 1 - x : x) * size.width, y * size.height);

    final path = Path();

    switch (icon) {
      case KidsButtonIcon.back:
      case KidsButtonIcon.next:
        // Стрижень і наконечник стрілки.
        path
          ..moveTo(p(0.08, 0.5).dx, p(0.08, 0.5).dy)
          ..lineTo(p(0.92, 0.5).dx, p(0.92, 0.5).dy)
          ..moveTo(p(0.55, 0.12).dx, p(0.55, 0.12).dy)
          ..lineTo(p(0.92, 0.5).dx, p(0.92, 0.5).dy)
          ..lineTo(p(0.55, 0.88).dx, p(0.55, 0.88).dy);

      case KidsButtonIcon.finish:
        // Пташка.
        path
          ..moveTo(size.width * 0.05, size.height * 0.55)
          ..lineTo(size.width * 0.38, size.height * 0.85)
          ..lineTo(size.width * 0.95, size.height * 0.18);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _KidsIconPainter oldDelegate) =>
      oldDelegate.icon != icon ||
      oldDelegate.color != color ||
      oldDelegate.strokeFactor != strokeFactor;
}
