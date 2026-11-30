import 'package:flutter/material.dart';
import 'package:school_tasks/core/theme/app_text_styles.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_button_config.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_answer_state.dart';
import 'package:school_tasks/features/learning/presentation/widgets/selection/adaptive_button_text.dart';

class ChoiceAnswerButton extends StatelessWidget {
  const ChoiceAnswerButton({
    super.key,
    required this.answer,
    required this.state,
    required this.onPressed,
    required this.isSelected,
    required this.buttonConfig,
    this.compactSize,
  });

  final String answer;
  final TaskAnswerState state;
  final VoidCallback? onPressed;
  final bool isSelected;
  final SelectionButtonConfig? buttonConfig;

  /// Якщо задано, кнопка квадратна цього розміру з великим шрифтом
  /// (для коротких варіантів: літер, складів).
  final double? compactSize;

  @override
  Widget build(BuildContext context) {
    final compact = compactSize != null;

    final textStyle = compact
        ? AppTextStyles.title.copyWith(
            fontSize: buttonConfig?.fontSize ?? compactSize! * 0.4,
          )
        : (buttonConfig == null
              ? AppTextStyles.title
              : AppTextStyles.title.copyWith(fontSize: buttonConfig!.fontSize));

    // У компактному режимі прибираємо внутрішні відступи кнопки,
    // щоб літера не стискалась.
    final style = compact
        ? _buttonStyle(context).merge(
            const ButtonStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
          )
        : _buttonStyle(context);

    return SizedBox(
      width: compactSize ?? buttonConfig?.buttonWidth ?? 200,
      height: compactSize ?? buttonConfig?.buttonHeight,
      child: FilledButton(
        onPressed: onPressed,
        style: style,
        child: AdaptiveButtonText(
          text: answer,
          textStyle: textStyle,
          maxLines: compact ? 1 : null,
          softWrap: !compact,
          textScaler: buttonConfig?.textScaler,
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    switch (state) {
      case TaskAnswerState.correct:
        return FilledButton.styleFrom(
          backgroundColor: Colors.green,
          disabledBackgroundColor: Colors.green,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          side: isSelected
              ? BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                )
              : null,
          shape: shape,
        );

      case TaskAnswerState.incorrect:
        return FilledButton.styleFrom(
          backgroundColor: Colors.red,
          disabledBackgroundColor: Colors.red,
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white,
          side: isSelected
              ? BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 3,
                )
              : null,
          shape: shape,
        );

      case TaskAnswerState.neutral:
        if (isSelected) {
          final colors = Theme.of(context).colorScheme;

          return FilledButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            side: BorderSide(color: colors.primary, width: 3),
            elevation: 6,
            shape: shape,
          );
        }

        return FilledButton.styleFrom(shape: shape);
    }
  }
}
