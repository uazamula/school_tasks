import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/evaluation/accuracy_result.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';
import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/falling_letters_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/falling_letters_game.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/presentation/widgets/falling_letters/falling_letters_painters.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/bubble_color_palette.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_option_bubble.dart';

/// Сцена гри «натискай літери, що падають» (фізична клавіатура).
///
/// Логіка живе в [FallingLettersGame], тут лише час, клавіші та малювання.
class FallingLettersTaskWidget extends StatefulWidget {
  const FallingLettersTaskWidget({
    super.key,
    required this.task,
    required this.onTaskAnswered,
    required this.onProgressStep,
    required this.onCorrectPair,
    required this.onIncorrectPair,
    required this.onIncorrectPairAttempt,
    required this.onAccuracyChanged,
    this.paused = false,
  });

  final FallingLettersTask task;
  final ValueChanged<TaskResult<List<bool>, List<String>>> onTaskAnswered;
  final VoidCallback onProgressStep;
  final VoidCallback onCorrectPair;
  final VoidCallback onIncorrectPair;

  /// Реєструє помилку; true — ліміт помилок вичерпано.
  final bool Function() onIncorrectPairAttempt;
  final ValueChanged<AccuracyResult> onAccuracyChanged;

  /// Поки true, час гри стоїть, а клавіші ігноруються.
  final bool paused;

  @override
  State<FallingLettersTaskWidget> createState() =>
      _FallingLettersTaskWidgetState();
}

/// Короткий ефект на літері, що вже розв'язана (лопання або падіння).
class _LetterEffect {
  const _LetterEffect({
    required this.index,
    required this.progress,
    required this.isPop,
    required this.start,
  });

  final int index;

  /// Положення літери на момент початку ефекту (0..1).
  final double progress;
  final bool isPop;
  final Duration start;
}

class _FallingLettersTaskWidgetState extends State<FallingLettersTaskWidget>
    with SingleTickerProviderStateMixin {
  static const Duration _popDuration = Duration(milliseconds: 280);
  static const Duration _missDuration = Duration(milliseconds: 450);
  static const Duration _shakeDuration = Duration(milliseconds: 300);

  /// Шлях падіння до лінії зіткнення в пікселях.
  double _travel = 0;

  int? _shakeIndex;
  Duration _shakeStart = Duration.zero;
  late final Ticker _ticker;
  final BubbleColorPalette _palette = BubbleColorPalette();

  FallingLettersGame? _game;
  late List<int> _lanes;
  late List<bool> _outcomes;
  int _laneCount = 1;
  double _width = 0;
  double _height = 0;

  final List<_LetterEffect> _effects = [];

  Duration _lastTick = Duration.zero;

  /// Час гри: росте лише поки гра йде (не на паузі).
  Duration _clock = Duration.zero;

  bool _stopped = false;
  bool _answered = false;

  bool _hintVisible = false;
  Timer? _hintTimer;

  String _hintText = '';

  static final RegExp _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

  double get _bubbleSize => widget.task.config.bubbleSize;

  @override
  void initState() {
    super.initState();

    _outcomes = List<bool>.filled(widget.task.letters.length, false);
    _ticker = createTicker(_onTick)..start();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _hintTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FallingLettersTaskWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.paused == oldWidget.paused) return;

    if (widget.paused) {
      _ticker.stop();
    } else if (!_stopped && !_answered && !_ticker.isActive) {
      // Тікер стартує з нуля, тож відлік різниці теж.
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  /// Створює гру після першого layout, коли відомий розмір сцени.
  void _ensureGame(double width, double height) {
    _width = width;
    _height = height;

    final config = widget.task.config;

    // Нижня межа падіння: бульбашка трохи заходить у паркан чи шпичаки.
    _travel = max(1.0, height - _bubbleSize - config.collisionOffset);

    if (_game != null) return;

    final pixelsPerSecond = config.speed * _bubbleSize;

    // Час падіння залежить від висоти сцени, швидкість у пікселях — ні.
    final fallDuration = Duration(
      microseconds: (_travel / pixelsPerSecond * 1e6).round(),
    );
    final interval = Duration(
      microseconds: (config.spacing / config.speed * 1e6).round(),
    );

    final game = FallingLettersGame(
      letters: widget.task.letters,
      matcher: KeyMatcher(
        widget.task.language,
        caseSensitive: widget.task.caseSensitive,
        wrongCase: widget.task.wrongCaseBehavior,
        targets: widget.task.letters,
      ),
      fallDuration: fallDuration,
      spawnInterval: interval,
      startDelay: config.startDelay,
    );

    _laneCount = max(1, (width / (_bubbleSize * 1.2)).floor());

    // Доріжки обираємо один раз; сусідні літери — на різних доріжках.
    final random = Random();
    final lanes = <int>[];
    var previous = -1;

    for (var i = 0; i < game.total; i++) {
      var lane = random.nextInt(_laneCount);

      if (_laneCount > 1 && lane == previous) {
        lane = (lane + 1 + random.nextInt(_laneCount - 1)) % _laneCount;
      }

      lanes.add(lane);
      previous = lane;
    }

    _lanes = lanes;
    _game = game;
  }

  void _onTick(Duration elapsed) {
    final delta = elapsed - _lastTick;
    _lastTick = elapsed;

    final game = _game;
    if (game == null || _stopped || _answered) return;

    _clock += delta;

    for (final index in game.tick(_clock)) {
      _onMissed(index);
      if (_stopped) return;
    }

    _effects.removeWhere((e) => _clock - e.start >= _durationOf(e));
    // Відповідь віддаємо після завершення останніх ефектів.
    if (game.isComplete && _effects.isEmpty) {
      _finish();
      return;
    }

    setState(() {});
  }
  Duration _durationOf(_LetterEffect effect) =>
      effect.isPop ? _popDuration : _missDuration;

  double _effectT(_LetterEffect effect) =>
      ((_clock - effect.start).inMicroseconds /
          _durationOf(effect).inMicroseconds)
          .clamp(0.0, 1.0);

  /// Спалах підлоги після пропущеної літери (швидко згасає).
  double _missFlash() {
    var flash = 0.0;

    for (final effect in _effects) {
      if (effect.isPop) continue;
      flash = max(flash, 1 - _effectT(effect) * 2);
    }

    return flash.clamp(0.0, 1.0);
  }

  /// Коливання найнижчої літери після неправильної клавіші.
  double _shakeOffset(int index) {
    if (index != _shakeIndex) return 0;

    final t =
        (_clock - _shakeStart).inMicroseconds / _shakeDuration.inMicroseconds;

    if (t < 0 || t >= 1) return 0;

    return sin(t * pi * 6) * (1 - t) * 6;
  }

  Color _floorColor(ColorScheme colors) {
    return widget.task.config.floor == FallingLettersFloor.spikes
        ? colors.outline
        : Color.lerp(const Color(0xFF8D6E63), colors.surface, 0.1)!;
  }
  void _onMissed(int index) {
    _effects.add(
      _LetterEffect(index: index, progress: 1, isPop: false, start: _clock),
    );

    if (_registerFailure()) return;

    widget.onProgressStep();
  }

  /// Реєструє помилку; true — ліміт вичерпано, гру зупинено.
  bool _registerFailure() {
    if (widget.onIncorrectPairAttempt()) {
      _stopped = true;
      _ticker.stop();
      return true;
    }

    widget.onIncorrectPair();
    return false;
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (_stopped || _answered || widget.paused) return false;

    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed) {
      return false;
    }

    final char = event.character;
    if (char == null || char.isEmpty || char.characters.length != 1) {
      return false;
    }

    _handleChar(char);

    return false;
  }

  void _handleChar(String char) {
    final game = _game;
    if (game == null) return;

    final visible = game.visibleIndices;
    final lowest = visible.isEmpty ? null : visible.first;

    switch (game.press(char)) {
      case KeyPressKind.hit:
        _outcomes[lowest!] = true;

        _effects.add(
          _LetterEffect(
            index: lowest,
            progress: game.progressOf(lowest),
            isPop: true,
            start: _clock,
          ),
        );

        widget.onCorrectPair();
        widget.onProgressStep();
        widget.onAccuracyChanged(
          AccuracyResult(correct: game.popped, total: game.total),
        );

        setState(() {});

      case KeyPressKind.wrong:
        if (lowest != null) {
          _shakeIndex = lowest;
          _shakeStart = _clock;
        }
        _registerFailure();

      case KeyPressKind.foreign:
        // Літера з іншої абетки: імовірно, не та розкладка клавіатури.
        if (char.toLowerCase() != char.toUpperCase()) {
          _showHint('Перемкни розкладку клавіатури на $_layoutName');
        }

      case KeyPressKind.wrongCase:
        final target = game.letters[lowest!];

        _showHint(
          target != target.toLowerCase()
              ? 'Натисни разом із Shift'
              : 'Відпусти Shift і перевір Caps Lock',
        );

      case KeyPressKind.noTarget:
        break;
    }
  }

  void _showHint(String text) {
    _hintTimer?.cancel();

    setState(() {
      _hintText = text;
      _hintVisible = true;
    });

    _hintTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _hintVisible = false);
    });
  }

  void _finish() {
    if (_answered) return;

    _answered = true;
    _ticker.stop();

    final game = _game!;
    final checked = widget.task.checkAnswer(List.of(_outcomes));

    widget.onTaskAnswered(
      TaskResult<List<bool>, List<String>>(
        state: checked.state,
        selectedAnswer: checked.selectedAnswer,
        solution: checked.solution,
        accuracy: AccuracyResult(correct: game.popped, total: game.total),
      ),
    );
  }

  String get _layoutName => switch (widget.task.language) {
    Language.uk => 'українську',
    Language.en => 'англійську',
    Language.tr => 'турецьку',
  };

  double _laneCenter(int lane) => _width / _laneCount * (lane + 0.5);

  Widget _buildLetter({
    required int index,
    required double progress,
    double opacity = 1,
    double scale = 1,
    double dx = 0,
    Color? color,
  }) {
    final task = widget.task;
    final letter = task.letters[index];
    final text = task.caseSensitive
        ? letter
        : task.displayCase.format(letter, task.language);

    // Розділові знаки дрібні: збільшуємо шрифт.
    final isSymbol = !_wordChar.hasMatch(text);

    return Positioned(
      left: _laneCenter(_lanes[index]) - _bubbleSize / 2 + dx,
      top: progress * _travel,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: FallingOptionBubble(
              text: text,
              color: color ?? _palette.colorFor(index),
              size: _bubbleSize,
              fontSizeFactor:
                  task.config.bubbleFontSizeFactor * (isSymbol ? 1.4 : 1),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // У прокручуваному макеті висота необмежена: беремо запасну.
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : 400.0;

        _ensureGame(width, height);

        final game = _game!;

        return SizedBox(
          width: width,
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                border: Border.all(color: colors.outlineVariant, width: 1.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  for (final index in game.visibleIndices)
                    _buildLetter(
                      index: index,
                      progress: game.progressOf(index),
                      dx: _shakeOffset(index),
                    ),
                  for (final effect in _effects) _buildEffect(effect),
                  if (widget.task.config.floor != FallingLettersFloor.none)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: widget.task.config.floorHeight,
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: FallingLettersFloorPainter(
                            floor: widget.task.config.floor,
                            color: _floorColor(colors),
                            flashColor: colors.error,
                            flash: _missFlash(),
                          ),
                        ),
                      ),
                    ),
                  for (final effect in _effects)
                    if (!effect.isPop) _buildShards(effect),
                  if (_hintVisible)
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 8,
                      child: IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Material(
                                color: colors.inverseSurface,
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    _hintText,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colors.onInverseSurface,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEffect(_LetterEffect effect) {
    final t = _effectT(effect);

    if (effect.isPop) {
      return _buildLetter(
        index: effect.index,
        progress: effect.progress,
        opacity: 1 - t,
        scale: 1 + 0.5 * t,
      );
    }

    // Пропущена літера лускає в точці зіткнення й червоніє.
    final error = Theme.of(context).colorScheme.error;

    return _buildLetter(
      index: effect.index,
      progress: effect.progress,
      opacity: 1 - t * 1.6,
      scale: 1 - 0.4 * t,
      color: Color.lerp(_palette.colorFor(effect.index), error, min(1.0, t * 3)),
    );
  }

  Widget _buildShards(_LetterEffect effect) {
    final size = _bubbleSize * 3;
    final centerX = _laneCenter(_lanes[effect.index]);
    final centerY = _travel + _bubbleSize / 2;

    return Positioned(
      left: centerX - size / 2,
      top: centerY - size / 2,
      width: size,
      height: size,
      child: IgnorePointer(
        child: CustomPaint(
          painter: FallingLettersShardsPainter(
            t: _effectT(effect),
            color: _palette.colorFor(effect.index),
            bubbleSize: _bubbleSize,
          ),
        ),
      ),
    );
  }
}
