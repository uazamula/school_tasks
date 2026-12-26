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

/// Лопання копії [child] поверх екрана в місці [globalRect].
/// Повертає Future, що завершується разом з ефектом.
Future<void> showPopOverlay(
  BuildContext context, {
  required Rect globalRect,
  required Widget child,
  double startScale = 1,
  Duration duration = const Duration(milliseconds: 280),
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final overlayBox = overlay.context.findRenderObject() as RenderBox;
  final rect = overlayBox.globalToLocal(globalRect.topLeft) & globalRect.size;
  final themed = InheritedTheme.captureAll(
    context,
    Material(type: MaterialType.transparency, child: child),
  );

  late final OverlayEntry entry;

  entry = OverlayEntry(
    builder: (_) => Positioned.fromRect(
      rect: rect,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: duration,
          onEnd: () {
            entry.remove();
            entry.dispose();
          },
          child: themed,
          builder: (_, t, child) => Opacity(
            opacity: (1 - t).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: startScale * (1 + 0.5 * t),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);

  return Future<void>.delayed(duration);
}
