import 'package:flutter/material.dart';

import 'package:school_tasks/features/learning/domain/tasks/task_answer_state.dart';

class VisualAnswerButton extends StatelessWidget {
  const VisualAnswerButton({
    super.key,
    required this.state,
    required this.isSelected,
    required this.onPressed,
    required this.child,
    this.size = 160,
  });

  final TaskAnswerState state;
  final bool isSelected;
  final VoidCallback? onPressed;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: onPressed,
        style: _buttonStyle(context),
        child: FittedBox(fit: BoxFit.contain, child: child),
      ),
    );
  }

  ButtonStyle _buttonStyle(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Після відповіді результат має пріоритет над вибором.
    final (background, foreground) = switch (state) {
      TaskAnswerState.correct =>
        isDark
            ? (const Color(0xFF2E7D32), Colors.white)
            : (const Color(0xFFC8E6C9), const Color(0xFF1B5E20)),
      TaskAnswerState.incorrect =>
        isDark
            ? (const Color(0xFFC62828), Colors.white)
            : (const Color(0xFFFFCDD2), const Color(0xFFB71C1C)),
      _ when isSelected => (colors.primaryContainer, colors.onPrimaryContainer),
      _ => (
        isDark ? const Color(0xFF4A4A4A) : colors.surfaceContainerHighest,
        isDark ? Colors.white : colors.onSurface,
      ),
    };

    final showSelection = isSelected && state == TaskAnswerState.neutral;
    final elevation = isSelected ? 6.0 : (isDark ? 3.0 : 2.0);

    // Вимкнена кнопка виглядає так само, як увімкнена.
    return ElevatedButton.styleFrom(
      padding: const EdgeInsets.all(6),
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: background,
      disabledForegroundColor: foreground,
      side: showSelection ? BorderSide(color: colors.primary, width: 3) : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ).copyWith(elevation: WidgetStatePropertyAll(elevation));
  }
}
