import 'dart:math';

import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';

/// Малює підлогу сцени: паркан або шпичаки на всю ширину.
class FallingLettersFloorPainter extends CustomPainter {
  FallingLettersFloorPainter({
    required this.floor,
    required this.color,
    required this.flashColor,
    required this.flash,
  });

  final FallingLettersFloor floor;
  final Color color;

  /// Колір короткого спалаху після пропущеної літери.
  final Color flashColor;

  /// Сила спалаху: 0 — немає, 1 — максимум.
  final double flash;

  @override
  void paint(Canvas canvas, Size size) {
    if (floor == FallingLettersFloor.none) return;

    final base = Color.lerp(color, flashColor, flash.clamp(0.0, 1.0))!;
    final paint = Paint()..color = base;

    switch (floor) {
      case FallingLettersFloor.none:
        return;
      case FallingLettersFloor.spikes:
        _paintSpikes(canvas, size, paint);
      case FallingLettersFloor.fence:
        _paintFence(canvas, size, paint);
    }
  }

  void _paintSpikes(Canvas canvas, Size size, Paint paint) {
    final target = max(8.0, size.height * 0.75);
    final count = max(1, (size.width / target).ceil());
    final width = size.width / count;

    final path = Path();

    for (var i = 0; i < count; i++) {
      final x = i * width;

      path
        ..moveTo(x, size.height)
        ..lineTo(x + width / 2, 0)
        ..lineTo(x + width, size.height)
        ..close();
    }

    canvas.drawPath(path, paint);
  }

  void _paintFence(Canvas canvas, Size size, Paint paint) {
    final target = max(6.0, size.height * 0.5);
    final gap = target * 0.25;
    final count = max(1, ((size.width + gap) / (target + gap)).ceil());
    final board = (size.width - (count - 1) * gap) / count;
    final tip = min(size.height * 0.3, board / 2);

    final path = Path();

    for (var i = 0; i < count; i++) {
      final x = i * (board + gap);

      path
        ..moveTo(x, size.height)
        ..lineTo(x, tip)
        ..lineTo(x + board / 2, 0)
        ..lineTo(x + board, tip)
        ..lineTo(x + board, size.height)
        ..close();
    }

    canvas.drawPath(path, paint);

    // Горизонтальна планка трохи темніша за дошки.
    final rail = Paint()..color = Color.lerp(paint.color, Colors.black, 0.2)!;

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.55, size.width, size.height * 0.14),
      rail,
    );
  }

  @override
  bool shouldRepaint(FallingLettersFloorPainter old) =>
      old.floor != floor || old.color != color || old.flash != flash;
}

/// Уламки лопнутої бульбашки: летять вгору й врозтіч, падають і згасають.
class FallingLettersShardsPainter extends CustomPainter {
  FallingLettersShardsPainter({
    required this.t,
    required this.color,
    required this.bubbleSize,
    this.spread = 0,
  });

  /// Прогрес ефекту 0..1.
  final double t;
  final Color color;
  final double bubbleSize;

  /// Ширина елемента: уламки вилітають по всій ширині.
  final double spread;

  static const int _count = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final eased = Curves.easeOut.transform(t);
    final paint = Paint()..color = color.withValues(alpha: 1 - t);

    for (var i = 0; i < _count; i++) {
      // Кути лише у верхній півплощині.
      final angle = -pi + pi * (i + 0.5) / _count;
      final reach = bubbleSize * (0.55 + 0.25 * (i % 3)) * eased;
      final gravity = t * t * bubbleSize * 0.5;

      final originX = spread * ((i + 0.5) / _count - 0.5);

      final position =
          center +
          Offset(originX + cos(angle) * reach, sin(angle) * reach + gravity);
      final side = bubbleSize * 0.14 * (1 - 0.5 * t);

      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(angle + t * 3)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: side, height: side),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(FallingLettersShardsPainter old) =>
      old.t != t || old.color != color;
}
