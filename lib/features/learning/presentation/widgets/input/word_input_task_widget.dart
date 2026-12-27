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
import '../shared/task_audio_widget.dart';
import '../shared/task_interaction_layout.dart';
import '../slot_assembly/read_aloud_sequence.dart';

class WordInputTaskWidget extends StatefulWidget {
  const WordInputTaskWidget({
    super.key,
    required this.task,
    required this.result,
    required this.onTaskAnswered,
    required this.feedbackEnabled,
    this.interactionScrollable = false,
    this.paused = false,
    this.onReadAloudChanged,
  });

  final WordInputTask task;
  final TaskResult<String, String>? result;
  final ValueChanged<TaskResult<String, String>> onTaskAnswered;
  final bool feedbackEnabled;
  final bool interactionScrollable;

  /// Поки true (діалог виходу), після озвучення не переходимо далі.
  final bool paused;

  /// true: почалося озвучення, false: закінчилося.
  final ValueChanged<bool>? onReadAloudChanged;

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

  ReadAloudSequence? _reading;
  Set<int> _highlightSlots = const {};

  final Map<String, AudioPlaybackController> _letterReaders = {};
  final AudioPlaybackController _wordReader = AudioPlaybackController();

  WordInputInteraction get _interaction => widget.task.wordInteraction;

  bool get _isConsumable => _interaction.keyMode == WordInputKeyMode.consumable;

  bool get _isAnswered => widget.result?.isAnswered ?? false;

  /// Введення заблоковане: є відповідь або триває озвучення.
  bool get _isLocked => _isAnswered || _reading != null;

  bool get _isFull => _typed.length >= _interaction.length;

  AudioPlaybackController _readerFor(String letter) =>
      _letterReaders.putIfAbsent(letter, AudioPlaybackController.new);

  Future<void> _playLetter(String letter) =>
      _letterReaders[letter]?.playAndWait() ?? Future<void>.value();

  @override
  void didUpdateWidget(covariant WordInputTaskWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.task != widget.task) {
      _reading?.skip();
      _reading = null;
      _highlightSlots = const {};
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
    _reading?.skip();
    _revealTimer?.cancel();
    super.dispose();
  }

  void _onKeyPressed(int keyIndex) {
    if (_isLocked || _isFull) return;

    // Клавіша, що вже використана, у режимі consumable недоступна.
    if (_isConsumable && _usedKeys.contains(keyIndex)) return;

    final letter = _interaction.keys[keyIndex];

    setState(() {
      _typed.add(letter);
      if (_isConsumable) _usedKeys.add(keyIndex);
    });

    unawaited(_playLetter(letter));
  }

  void _onBackspace() {
    if (_isLocked || _typed.isEmpty) return;

    setState(() {
      _typed.removeLast();
      if (_isConsumable) _usedKeys.removeLast();
    });
  }

  Future<void> _confirm() async {
    if (_isLocked || !_isFull) return;

    final result = widget.task.checkAnswer(_typed.join());

    if (widget.task.readAloud == null || !result.isCorrect) {
      widget.onTaskAnswered(result);
      return;
    }

    final answer = widget.task.answerLetters;
    final sequence = ReadAloudSequence(
      slotCount: answer.length,
      playSlot: (slot) => _playLetter(answer[slot]),
      playWord: _wordReader.playAndWait,
      onHighlight: (slots) {
        if (mounted) setState(() => _highlightSlots = slots);
      },
    );

    widget.onReadAloudChanged?.call(true);
    setState(() => _reading = sequence);

    await sequence.run();

    // Поки відкрито діалог виходу, далі не переходимо.
    while (mounted && widget.paused) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    if (!mounted) return;

    widget.onReadAloudChanged?.call(false);
    setState(() => _reading = null);
    widget.onTaskAnswered(result);
  }

  @override
  Widget build(BuildContext context) {
    final reading = _reading;

    return TaskInteractionLayout(
      scrollable: widget.interactionScrollable,
      content: Stack(
        children: [
          SizedBox(
            width: _areaWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSlots(context),
                const SizedBox(height: AppSpacing.lg),
                _buildKeyboard(context),
                _buildAudioHosts(),
              ],
            ),
          ),
          // Дотик пропускає озвучення.
          if (reading != null)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: reading.skip,
              ),
            ),
        ],
      ),
      confirmation: ConfirmButton(
        onPressed: _isLocked || !_isFull ? null : () => unawaited(_confirm()),
      ),
    );
  }

  Widget _buildAudioHosts() {
    final wordAudio = widget.task.readAloud?.wordAudio;

    return Offstage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final letter in _interaction.keys.toSet())
            if (widget.task.letterAudio[letter] case final audio?)
              TaskAudioWidget(
                key: ValueKey(letter),
                content: audio,
                interactive: false,
                showIcon: false,
                controller: _readerFor(letter),
              ),
          if (wordAudio != null)
            TaskAudioWidget(
              content: wordAudio,
              interactive: false,
              showIcon: false,
              controller: _wordReader,
            ),
        ],
      ),
    );
  }

  Widget _buildSlots(BuildContext context) {
    final answer = widget.task.answerLetters;
    final matches = _isLocked && widget.feedbackEnabled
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
    final isCursor = index == _typed.length && !_isLocked;
    final highlighted = _highlightSlots.contains(index);

    final Color background;
    final Color textColor;

    if (highlighted) {
      background = colors.primaryContainer;
      textColor = colors.onPrimaryContainer;
    } else if (isCorrect != null) {
      background = isCorrect ? Colors.green : colors.error;
      textColor = Colors.white;
    } else {
      background = letter == null
          ? colors.surfaceContainerHighest
          : colors.primaryContainer;
      textColor = colors.onSurface;
    }

    return AnimatedScale(
      scale: highlighted ? 1.12 : 1,
      duration: const Duration(milliseconds: 150),
      child: Material(
        child: Container(
          width: _slotSize,
          height: _slotSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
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
                    child: _letterText(widget.task.display(letter), textColor),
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
            onPressed: _isLocked || _typed.isEmpty ? null : _onBackspace,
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
        onPressed: _isLocked || used || _isFull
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
