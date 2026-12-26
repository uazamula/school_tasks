import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../domain/results/task_result.dart';
import '../../../domain/task_data/word_input_task_data.dart';
import '../../../domain/tasks/interactions/word_input_interaction.dart';
import '../../../domain/tasks/word_input_feedback.dart';
import '../../../domain/tasks/word_input_task.dart';
import '../shared/confirm_button.dart';
import '../shared/task_interaction_layout.dart';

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

  /// Чи замінені вже неправильні літери правильними.
  bool _revealed = false;
  Timer? _revealTimer;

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
      _revealTimer?.cancel();
      _revealed = false;
      return;
    }

    final justAnswered =
        !(oldWidget.result?.isAnswered ?? false) && _isAnswered;

    if (justAnswered && widget.feedbackEnabled && widget.result!.isIncorrect) {
      _revealTimer = Timer(WordInputFeedback.correctionDelay, () {
        if (mounted) setState(() => _revealed = true);
      });
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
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

  Widget _buildSlots(BuildContext context) {
    final answer = widget.task.answerLetters;
    final matches = _isAnswered && widget.feedbackEnabled
        ? WordInputFeedback.compare(_typed, answer)
        : null;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < _interaction.length; i++)
          _buildSlot(
            context,
            index: i,
            letter: i < _typed.length
                ? (_revealed ? answer[i] : _typed[i])
                : null,
            isCorrect: matches?[i],
          ),
      ],
    );
  }

  /// [isCorrect] null: фідбеку немає.
  Widget _buildSlot(
    BuildContext context, {
    required int index,
    required String? letter,
    required bool? isCorrect,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isCursor = index == _typed.length && !_isAnswered;

    return Material(
      child: Container(
        width: _slotSize,
        height: _slotSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: switch (isCorrect) {
            true => Colors.green,
            false => colors.error,
            null =>
              letter == null
                  ? colors.surfaceContainerHighest
                  : colors.primaryContainer,
          },
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isCursor ? colors.primary : colors.outline,
            width: isCursor ? 3 : 1,
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: letter == null
              ? const SizedBox.shrink()
              : KeyedSubtree(
                  key: ValueKey(letter),
                  child: _letterText(
                    widget.task.display(letter),
                    isCorrect == null ? colors.onSurface : Colors.white,
                  ),
                ),
        ),
      ),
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
