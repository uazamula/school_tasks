import 'package:flutter/material.dart';

/// Ховає вміст зі збереженням місця. Якщо [pop], то при приховуванні
/// вміст коротко збільшується й згасає (лопання).
class PopOnHide extends StatefulWidget {
  const PopOnHide({
    super.key,
    required this.hidden,
    required this.child,
    this.pop = false,
    this.duration = const Duration(milliseconds: 280),
  });

  final bool hidden;
  final bool pop;
  final Widget child;
  final Duration duration;

  @override
  State<PopOnHide> createState() => _PopOnHideState();
}

class _PopOnHideState extends State<PopOnHide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didUpdateWidget(covariant PopOnHide oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.hidden && !oldWidget.hidden && widget.pop) {
      _controller.forward(from: 0);
    } else if (!widget.hidden && oldWidget.hidden) {
      _controller.value = 0;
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
      child: widget.child,
      builder: (context, child) {
        final popping = _controller.isAnimating;
        final t = _controller.value;

        // Сховані елементи не реагують на дотик, але місце лишається.
        final opacity = widget.hidden ? (popping ? 1 - t : 0.0) : 1.0;
        final scale = popping ? 1 + 0.5 * t : 1.0;

        return IgnorePointer(
          ignoring: widget.hidden,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
    );
  }
}
