import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_tasks/core/extensions/context_extension.dart';
import 'package:school_tasks/core/theme/app_colors.dart';
import 'package:school_tasks/core/ui/kids_ui_controller.dart';

/// Кнопка підтвердження відповіді. У дорослому режимі звичайна,
/// у дитячому кругла з галочкою.
class ConfirmButton extends ConsumerWidget {
  const ConfirmButton({super.key, required this.onPressed});

  /// null — кнопка неактивна.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kids = ref.watch(kidsUiControllerProvider).valueOrNull ?? false;

    if (!kids) {
      return FilledButton(
        onPressed: onPressed,
        child: const Text('Підтвердити'),
      );
    }

    return _KidsConfirmButton(onPressed: onPressed);
  }
}

class _KidsConfirmButton extends StatefulWidget {
  const _KidsConfirmButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  State<_KidsConfirmButton> createState() => _KidsConfirmButtonState();
}

class _KidsConfirmButtonState extends State<_KidsConfirmButton> {
  static const double _size = 64;

  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final background = _enabled
        ? AppColors.confirm
        : colors.surfaceContainerHighest;

    final foreground = _enabled
        ? Colors.white
        : colors.onSurfaceVariant.withValues(alpha: 0.5);

    return Semantics(
      button: true,
      enabled: _enabled,
      label: 'Підтвердити',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: widget.onPressed,
        // Легке пружне натискання.
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
              border: Border.all(
                color: _enabled
                    ? AppColors.confirmBorder
                    : colors.outlineVariant,
                width: 3,
              ),
            ),
            child: Icon(Icons.check_rounded, size: 36, color: foreground),
          ),
        ),
      ),
    );
  }
}
