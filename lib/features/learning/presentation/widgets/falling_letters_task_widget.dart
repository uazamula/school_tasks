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
import 'package:school_tasks/features/learning/domain/tasks/keyboard/falling_schedule.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/presentation/widgets/falling_letters/falling_letters_painters.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/bubble_color_palette.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_option_bubble.dart';

/// Сцена гри «натискай елементи, що падають» (фізична клавіатура).
///
/// Елемент — одна літера (бульбашка) або слово чи фраза (плитка).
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

/// Короткий ефект на елементі, що вже розв'язаний (лопання або падіння).
class _LetterEffect {
  const _LetterEffect({
    required this.index,
    required this.progress,
    required this.isPop,
    required this.start,
    required this.typed,
  });

  final int index;

  /// Положення елемента на момент початку ефекту (0..1).
  final double progress;
  final bool isPop;
  final Duration start;

  /// Скільки символів було набрано на цей момент.
  final int typed;
}

class _FallingLettersTaskWidgetState extends State<FallingLettersTaskWidget>
    with SingleTickerProviderStateMixin {
  static const Duration _popDuration = Duration(milliseconds: 280);
  static const Duration _missDuration = Duration(milliseconds: 450);
  static const Duration _shakeDuration = Duration(milliseconds: 300);

  static final RegExp _wordChar = RegExp(r'[\p{L}\p{N}]', unicode: true);

  late final Ticker _ticker;
  final BubbleColorPalette _palette = BubbleColorPalette();

  FallingLettersGame? _game;

  /// Центр і ширина кожного елемента по горизонталі.
  late List<double> _centers;
  late List<double> _widths;

  late List<bool> _outcomes;
  double _width = 0;
  double _height = 0;

  /// Шлях падіння до лінії зіткнення в пікселях.
  double _travel = 0;

  final List<_LetterEffect> _effects = [];

  Duration _lastTick = Duration.zero;

  /// Час гри: росте лише поки гра йде (не на паузі).
  Duration _clock = Duration.zero;

  bool _stopped = false;
  bool _answered = false;

  bool _hintVisible = false;
  String _hintText = '';
  Timer? _hintTimer;

  int? _shakeIndex;
  Duration _shakeStart = Duration.zero;

  double get _bubbleSize => widget.task.config.bubbleSize;

  double get _tilePadding => _bubbleSize * 0.35;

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

  /// Регістр показу: як задано або за displayCase.
  String _display(String char) {
    final task = widget.task;

    return task.caseSensitive
        ? char
        : task.displayCase.format(char, task.language);
  }

  TextStyle _tileStyle(BuildContext context) {
    final base = Theme.of(context).textTheme.titleMedium;

    return (base ?? const TextStyle()).copyWith(
      fontSize:
          (base?.fontSize ?? 16) * widget.task.config.bubbleFontSizeFactor,
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );
  }

  /// Ширина плитки за довжиною тексту, але не ширша за сцену.
  double _measureTile(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();

    final width = painter.width;
    painter.dispose();

    return min(
      max(width + 2 * _tilePadding + 3, _bubbleSize * 1.2),
      _width - 16,
    );
  }

  /// Створює гру після першого layout, коли відомий розмір сцени.
  void _ensureGame(double width, double height) {
    _width = width;
    _height = height;

    final config = widget.task.config;

    // Нижня межа падіння: елемент трохи заходить у паркан чи шпичаки.
    _travel = max(1.0, height - _bubbleSize - config.collisionOffset);

    if (_game != null) return;

    final items = widget.task.letters;

    final matcher = KeyMatcher(
      widget.task.language,
      caseSensitive: widget.task.caseSensitive,
      wrongCase: widget.task.wrongCaseBehavior,
      targets: items,
    );

    final secondsPerChar = config.secondsPerChar;
    final pixelsPerSecond = config.speed * _bubbleSize;

    final FallingLettersGame game;

    if (secondsPerChar == null) {
      // Режим літер: рівні інтервали, швидкість у висотах бульбашки за секунду.
      final fallDuration = Duration(
        microseconds: (_travel / pixelsPerSecond * 1e6).round(),
      );
      final interval = Duration(
        microseconds: (config.spacing / config.speed * 1e6).round(),
      );

      game = FallingLettersGame(
        items: items,
        matcher: matcher,
        fallDuration: fallDuration,
        spawnInterval: interval,
        startDelay: config.startDelay,
      );
    } else {
      // Режим слів: час падіння й інтервали залежать від довжини слів.
      final schedule = FallingSchedule.byLength(
        lengths: [for (final item in items) item.characters.length],
        travelPx: _travel,
        speedPxPerSecond: pixelsPerSecond,
        spacingPx: config.spacing * _bubbleSize,
        secondsPerChar: secondsPerChar,
        reserveSeconds: config.reserveSeconds,
        startDelay: config.startDelay,
      );

      game = FallingLettersGame.scheduled(
        items: items,
        matcher: matcher,
        fallDuration: schedule.fallDuration,
        spawnTimes: schedule.spawnTimes,
      );
    }

    _layoutItems(game);
    _game = game;
  }

  /// Обирає ширину й горизонтальне положення кожного елемента.
  void _layoutItems(FallingLettersGame game) {
    final style = _tileStyle(context);
    final random = Random();
    final laneCount = max(1, (_width / (_bubbleSize * 1.2)).floor());

    final centers = <double>[];
    final widths = <double>[];

    var previousLane = -1;
    double? previousCenter;

    for (var i = 0; i < game.total; i++) {
      final chars = game.charsOf(i);

      if (chars.length == 1) {
        // Бульбашка: доріжка, відмінна від попередньої.
        var lane = random.nextInt(laneCount);

        if (laneCount > 1 && lane == previousLane) {
          lane = (lane + 1 + random.nextInt(laneCount - 1)) % laneCount;
        }

        previousLane = lane;
        widths.add(_bubbleSize);
        centers.add(_width / laneCount * (lane + 0.5));
        previousCenter = centers.last;
        continue;
      }

      // Плитка: випадковий центр, помітно відмінний від попереднього.
      final tileWidth = _measureTile(chars.map(_display).join(), style);
      final minCenter = tileWidth / 2 + 8;
      final maxCenter = _width - tileWidth / 2 - 8;

      var center = _width / 2;

      if (maxCenter > minCenter) {
        for (var attempt = 0; attempt < 8; attempt++) {
          center = minCenter + random.nextDouble() * (maxCenter - minCenter);

          if (previousCenter == null ||
              (center - previousCenter).abs() >= _width * 0.25) {
            break;
          }
        }
      }

      widths.add(tileWidth);
      centers.add(center);
      previousCenter = center;
    }

    _centers = centers;
    _widths = widths;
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

  void _onMissed(int index) {
    final game = _game!;
    final typed = game.typedOf(index);

    _effects.add(
      _LetterEffect(
        index: index,
        progress: 1,
        isPop: false,
        start: _clock,
        typed: typed,
      ),
    );

    if (_registerFailure()) return;

    // Ненабрані символи розв'язано (пропущено): рухаємо прогрес.
    final remaining = game.charsOf(index).length - typed;

    for (var i = 0; i < remaining; i++) {
      widget.onProgressStep();
    }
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

    // true для оброблених клавіш: пробіл не натисне сфокусовану кнопку.
    return _handleChar(char);
  }

  /// Обробляє символ; повертає true, якщо клавішу використано грою.
  bool _handleChar(String char) {
    final game = _game;
    if (game == null) return false;

    final visible = game.visibleIndices;
    final lowest = visible.isEmpty ? null : visible.first;

    switch (game.press(char)) {
      case KeyPressKind.hit:
        final hitIndex = lowest!;

        _outcomes[hitIndex] = true;

        _effects.add(
          _LetterEffect(
            index: hitIndex,
            progress: game.progressOf(hitIndex),
            isPop: true,
            start: _clock,
            typed: game.charsOf(hitIndex).length,
          ),
        );

        _reportCorrectChar(game);
        return true;

      case KeyPressKind.progress:
        _reportCorrectChar(game);
        return true;

      case KeyPressKind.wrong:
        if (lowest != null) {
          _shakeIndex = lowest;
          _shakeStart = _clock;
        }
        _registerFailure();
        return true;

      case KeyPressKind.wrongCase:
        final caseIndex = lowest!;
        final target = game.charsOf(caseIndex)[game.typedOf(caseIndex)];

        _showHint(
          target != target.toLowerCase()
              ? 'Натисни разом із Shift'
              : 'Відпусти Shift і перевір Caps Lock',
        );
        return true;

      case KeyPressKind.foreign:
        // Літера з іншої абетки: імовірно, не та розкладка клавіатури.
        if (char.toLowerCase() != char.toUpperCase()) {
          _showHint('Перемкни розкладку клавіатури на $_layoutName');
        }
        return false;

      case KeyPressKind.noTarget:
        return true;
    }
  }

  /// Правильний символ: звук, прогрес і точність (за символами).
  void _reportCorrectChar(FallingLettersGame game) {
    widget.onCorrectPair();
    widget.onProgressStep();
    widget.onAccuracyChanged(
      AccuracyResult(correct: game.correctChars, total: game.totalChars),
    );

    setState(() {});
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
        accuracy: AccuracyResult(
          correct: game.correctChars,
          total: game.totalChars,
        ),
      ),
    );
  }

  String get _layoutName => switch (widget.task.language) {
    Language.uk => 'українську',
    Language.en => 'англійську',
    Language.tr => 'турецьку',
  };

  Duration _durationOf(_LetterEffect effect) =>
      effect.isPop ? _popDuration : _missDuration;

  double _effectT(_LetterEffect effect) =>
      ((_clock - effect.start).inMicroseconds /
              _durationOf(effect).inMicroseconds)
          .clamp(0.0, 1.0);

  /// Спалах підлоги після пропущеного елемента (швидко згасає).
  double _missFlash() {
    var flash = 0.0;

    for (final effect in _effects) {
      if (effect.isPop) continue;
      flash = max(flash, 1 - _effectT(effect) * 2);
    }

    return flash.clamp(0.0, 1.0);
  }

  /// Коливання найнижчого елемента після неправильної клавіші.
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

  /// Плитка слова: набраний префікс притемнений, наступний символ виділено.
  Widget _buildTile({
    required int index,
    required int typed,
    required Color color,
  }) {
    final chars = _game!.charsOf(index);
    final style = _tileStyle(context);

    final done = chars.take(typed).map(_display).join();
    final next = typed < chars.length ? _display(chars[typed]) : '';
    final rest = chars.skip(typed + 1).map(_display).join();

    return Container(
      width: _widths[index],
      height: _bubbleSize,
      padding: EdgeInsets.symmetric(horizontal: _tilePadding),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_bubbleSize * 0.3),
        border: Border.all(
          color: Color.lerp(color, Colors.white, 0.55)!,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          TextSpan(
            style: style,
            children: [
              TextSpan(
                text: done,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
              ),
              TextSpan(
                text: next,
                style: TextStyle(
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(text: rest),
            ],
          ),
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }

  Widget _buildItem({
    required int index,
    required int typed,
    required double progress,
    double opacity = 1,
    double scale = 1,
    double dx = 0,
    Color? color,
  }) {
    final task = widget.task;
    final chars = _game!.charsOf(index);
    final itemColor = color ?? _palette.colorFor(index);

    final Widget body;

    if (chars.length == 1) {
      final text = _display(chars.single);

      // Розділові знаки дрібні: збільшуємо шрифт.
      final isSymbol = !_wordChar.hasMatch(text);

      body = FallingOptionBubble(
        text: text,
        color: itemColor,
        size: _bubbleSize,
        fontSizeFactor: task.config.bubbleFontSizeFactor * (isSymbol ? 1.4 : 1),
        onTap: () {},
      );
    } else {
      body = _buildTile(index: index, typed: typed, color: itemColor);
    }

    return Positioned(
      left: _centers[index] - _widths[index] / 2 + dx,
      top: progress * _travel,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(scale: scale, child: body),
        ),
      ),
    );
  }

  Widget _buildEffect(_LetterEffect effect) {
    final t = _effectT(effect);
    final isTile = _game!.charsOf(effect.index).length > 1;

    if (effect.isPop) {
      return _buildItem(
        index: effect.index,
        typed: effect.typed,
        progress: effect.progress,
        opacity: 1 - t,
        scale: 1 + (isTile ? 0.15 : 0.5) * t,
      );
    }

    // Пропущений елемент лускає в точці зіткнення й червоніє.
    final error = Theme.of(context).colorScheme.error;

    return _buildItem(
      index: effect.index,
      typed: effect.typed,
      progress: effect.progress,
      opacity: 1 - t * 1.6,
      scale: 1 - 0.4 * t,
      color: Color.lerp(
        _palette.colorFor(effect.index),
        error,
        min(1.0, t * 3),
      ),
    );
  }

  Widget _buildShards(_LetterEffect effect) {
    final spread = _widths[effect.index];
    final width = spread + _bubbleSize * 2;
    final height = _bubbleSize * 3;
    final centerY = _travel + _bubbleSize / 2;

    return Positioned(
      left: _centers[effect.index] - width / 2,
      top: centerY - height / 2,
      width: width,
      height: height,
      child: IgnorePointer(
        child: CustomPaint(
          painter: FallingLettersShardsPainter(
            t: _effectT(effect),
            color: _palette.colorFor(effect.index),
            bubbleSize: _bubbleSize,
            spread: spread,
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
        final config = widget.task.config;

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
                    _buildItem(
                      index: index,
                      typed: game.typedOf(index),
                      progress: game.progressOf(index),
                      dx: _shakeOffset(index),
                    ),
                  for (final effect in _effects) _buildEffect(effect),
                  if (config.floor != FallingLettersFloor.none)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: config.floorHeight,
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: FallingLettersFloorPainter(
                            floor: config.floor,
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
}
