import 'package:flutter/material.dart';

/// Короткий спалах слота: запускається зміною [token], якщо слот [active].
class SlotFlash extends StatefulWidget {
  const SlotFlash({
    super.key,
    required this.token,
    required this.active,
    required this.builder,
    this.duration = const Duration(milliseconds: 400),
  });

  /// Зміна значення запускає спалах у слотах з [active] = true.
  final int token;

  /// Чи має цей слот блимнути на зміну [token].
  final bool active;

  /// Будує вміст; [flash] — сила спалаху від 0 до 1.
  final Widget Function(BuildContext context, double flash) builder;

  final Duration duration;

  @override
  State<SlotFlash> createState() => _SlotFlashState();
}

class _SlotFlashState extends State<SlotFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didUpdateWidget(covariant SlotFlash oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.token != oldWidget.token && widget.active) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Швидке наростання, потім плавне згасання.
  double _flashAt(double t) => t < 0.15 ? t / 0.15 : 1 - (t - 0.15) / 0.85;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final flash = _controller.isAnimating
            ? _flashAt(_controller.value)
            : 0.0;

        return widget.builder(context, flash);
      },
    );
  }
}
