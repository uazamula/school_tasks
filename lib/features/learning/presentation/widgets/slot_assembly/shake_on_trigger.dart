import 'dart:math';

import 'package:flutter/material.dart';

/// Коротка тряска з червоним спалахом, що запускається зміною [trigger].
///
/// Тряска: згасаючий синус, як у FallingLetters. Силу спалаху (1 → 0)
/// віддаємо в [builder], щоб він міг підфарбувати вміст.
class ShakeOnTrigger extends StatefulWidget {
  const ShakeOnTrigger({
    super.key,
    required this.trigger,
    required this.builder,
    this.duration = const Duration(milliseconds: 300),
    this.amplitude = 6,
  });

  /// Зміна значення запускає тряску.
  final int trigger;

  /// Будує вміст; [flash] — сила спалаху від 1 до 0.
  final Widget Function(BuildContext context, double flash) builder;

  final Duration duration;

  /// Початкове відхилення в пікселях.
  final double amplitude;

  @override
  State<ShakeOnTrigger> createState() => _ShakeOnTriggerState();
}

class _ShakeOnTriggerState extends State<ShakeOnTrigger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didUpdateWidget(covariant ShakeOnTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.trigger != oldWidget.trigger) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // Поза анімацією вміст стоїть без зміщення й підфарбування.
        final active = _controller.isAnimating;
        final t = _controller.value;

        final dx = active ? sin(t * pi * 6) * (1 - t) * widget.amplitude : 0.0;
        final flash = active ? 1 - t : 0.0;

        return Transform.translate(
          offset: Offset(dx, 0),
          child: widget.builder(context, flash),
        );
      },
    );
  }
}
