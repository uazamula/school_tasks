import 'dart:async';

import 'package:flutter/material.dart';

/// Плавна зміна завдань: старе згасає, потім зʼявляється нове.
///
/// Одночасно в дереві лише одне завдання. Поки триває перехід,
/// дотики заблоковані.
class TaskTransition extends StatefulWidget {
  const TaskTransition({super.key, required this.taskKey, required this.child});

  /// Зміна ключа запускає перехід.
  final Object taskKey;
  final Widget child;

  @override
  State<TaskTransition> createState() => _TaskTransitionState();
}

class _TaskTransitionState extends State<TaskTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    reverseDuration: const Duration(milliseconds: 120),
    value: 1,
  );

  late final Animation<double> _scale = _controller.drive(
    Tween<double>(begin: 0.96, end: 1).chain(CurveTween(curve: Curves.easeOut)),
  );

  /// Старе завдання, поки воно згасає.
  Widget? _outgoing;
  Object? _outgoingKey;

  @override
  void didUpdateWidget(covariant TaskTransition oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.taskKey == widget.taskKey) return;

    if (_outgoing == null) {
      _outgoing = oldWidget.child;
      _outgoingKey = oldWidget.taskKey;
    }

    unawaited(_switch());
  }

  Future<void> _switch() async {
    await _controller.reverse();
    if (!mounted) return;

    setState(() {
      _outgoing = null;
      _outgoingKey = null;
    });

    await _controller.forward();

    // Перебудова знімає блокування дотиків.
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaving = _outgoing != null;

    return IgnorePointer(
      ignoring: leaving || _controller.isAnimating,
      // Фокус забираємо лише в старого, щоб нове отримало autofocus.
      child: ExcludeFocus(
        excluding: leaving,
        child: FadeTransition(
          opacity: _controller,
          child: ScaleTransition(
            scale: _scale,
            child: KeyedSubtree(
              key: ObjectKey(_outgoingKey ?? widget.taskKey),
              child: _outgoing ?? widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
