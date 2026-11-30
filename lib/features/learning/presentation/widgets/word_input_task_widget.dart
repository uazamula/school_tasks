import 'package:flutter/material.dart';
import 'package:school_tasks/core/theme/app_spacing.dart';
import 'package:school_tasks/core/theme/app_text_styles.dart';
import 'package:school_tasks/features/learning/domain/task_data/word_input_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/word_input_interaction.dart';
import 'package:school_tasks/features/learning/domain/tasks/word_input_task.dart';
import 'package:school_tasks/features/learning/presentation/widgets/confirm_button.dart';
import 'package:school_tasks/features/learning/presentation/widgets/task_interaction_layout.dart';

class WordInputTaskWidget extends StatefulWidget {
  const WordInputTaskWidget({
    super.key,
    required this.task,
    required this.result,
    required this.onTaskAnswered,
    required this.feedbackEnabled,
    this.interactionScrollable = false,
  });

  final WordInputTask task;
  final TaskResult<String, String>? result;
  final ValueChanged<TaskResult<String, String>> onTaskAnswered;
  final bool feedbackEnabled;
  final bool interactionScrollable;

  @override
  State<WordInputTaskWidget> createState() => _WordInputTaskWidgetState();
}

class _WordInputTaskWidgetState extends State<WordInputTaskWidget> {
  // Ширина робочої області та розміри елементів (логічні пікселі).
  static const double _areaWidth = 320;
  static const double _slotSize = 44;
  static const double _keySize = 52;

  // Введені літери (нижній регістр).
  final List<String> _typed = [];

  // Індекси натиснутих клавіш (лише для режиму consumable).
  final List<int> _usedKeys = [];

  WordInputInteraction get _interaction => widget.task.wordInteraction;

  bool get _isConsumable => _interaction.keyMode == WordInputKeyMode.consumable;

  bool get _isAnswered => widget.result?.isAnswered ?? false;

  bool get _isFull => _typed.length >= _interaction.length;

  @override
  void didUpdateWidget(covariant WordInputTaskWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.task != widget.task) {
      _typed.clear();
      _usedKeys.clear();
    }
  }

  void _onKeyPressed(int keyIndex) {
    if (_isAnswered || _isFull) return;

    // Клавіша, що вже використана, у режимі consumable недоступна.
    if (_isConsumable && _usedKeys.contains(keyIndex)) return;

    setState(() {
      _typed.add(_interaction.keys[keyIndex]);
      if (_isConsumable) _usedKeys.add(keyIndex);
    });
  }

  void _onBackspace() {
    if (_isAnswered || _typed.isEmpty) return;

    setState(() {
      _typed.removeLast();
      if (_isConsumable) _usedKeys.removeLast();
    });
  }

  void _confirm() {
    if (_isAnswered || !_isFull) return;

    widget.onTaskAnswered(widget.task.checkAnswer(_typed.join()));
  }

  @override
  Widget build(BuildContext context) {
    return TaskInteractionLayout(
      scrollable: widget.interactionScrollable,
      content: SizedBox(
        width: _areaWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSlots(context),
            if (_showCorrectWord) ...[
              const SizedBox(height: AppSpacing.md),
              _buildCorrectWord(context),
            ],
            const SizedBox(height: AppSpacing.lg),
            _buildKeyboard(context),
          ],
        ),
      ),
      confirmation: ConfirmButton(
        onPressed: _isAnswered || !_isFull ? null : _confirm,
      ),
    );
  }

  /// Після помилкової відповіді (у режимі фідбеку) показуємо правильне слово.
  bool get _showCorrectWord =>
      _isAnswered && widget.feedbackEnabled && widget.result!.isIncorrect;

  Widget _buildSlots(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final feedback = _isAnswered && widget.feedbackEnabled;
    final isCorrect = widget.result?.isCorrect ?? false;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < _interaction.length; i++)
          Material(
            child: Container(
              width: _slotSize,
              height: _slotSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: feedback
                    ? (isCorrect ? Colors.green : colors.error)
                    : (i < _typed.length
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: i == _typed.length && !_isAnswered
                      ? colors.primary
                      : colors.outline,
                  width: i == _typed.length && !_isAnswered ? 3 : 1,
                ),
              ),
              child: i < _typed.length
                  ? _letterText(
                      widget.task.display(_typed[i]),
                      feedback ? Colors.white : colors.onSurface,
                    )
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildCorrectWord(BuildContext context) {
    final word = widget.task.answerLetters.map(widget.task.display).join();

    return Text(
      word,
      textScaler: TextScaler.noScaling,
      style: AppTextStyles.title.copyWith(color: Colors.green),
    );
  }

  Widget _buildKeyboard(BuildContext context) {
    final keys = _interaction.keys;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < keys.length; i++) _buildKey(i),
        // Backspace стоїть в одному ряду з літерами.
        SizedBox(
          width: _keySize,
          height: _keySize,
          child: FilledButton.tonal(
            onPressed: _isAnswered || _typed.isEmpty ? null : _onBackspace,
            style: FilledButton.styleFrom(padding: EdgeInsets.zero),
            child: const Icon(Icons.backspace_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildKey(int index) {
    final used = _isConsumable && _usedKeys.contains(index);

    return SizedBox(
      width: _keySize,
      height: _keySize,
      child: FilledButton(
        // Використана клавіша гасне (вимкнений стан).
        onPressed: _isAnswered || used || _isFull
            ? null
            : () => _onKeyPressed(index),
        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
        child: _letterText(widget.task.display(_interaction.keys[index]), null),
      ),
    );
  }

  Widget _letterText(String text, Color? color) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        textScaler: TextScaler.noScaling,
        style: AppTextStyles.title.copyWith(color: color),
      ),
    );
  }
}
