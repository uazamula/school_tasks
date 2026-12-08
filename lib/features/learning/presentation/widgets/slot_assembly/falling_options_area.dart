import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';
import 'package:school_tasks/features/learning/presentation/widgets/falling_letters/falling_letters_painters.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_block_layout.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_option_bubble.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/pop_on_hide.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/shake_on_trigger.dart';

/// Область, у якій блок бульбашок падає як ціле.
///
/// Час падіння живе тут (власний тікер), тож пауза — це просто
/// [running] = false. Коли видимий низ блока торкається краю, блок
/// зупиняється й викликається [onReachedEdge]. Нове падіння батько
/// запускає, змінюючи [runId]: блок ще [restartDelay] стоїть унизу,
/// потім повертається нагору.
///
/// Бульбашки можуть бути розтягнутими ([itemWidths]). Якщо блок не
/// вміщується в область, стискається вертикальний крок рядів, а потім
/// розмір бульбашок (див. [FallingBlockLayout.fit]).
class FallingOptionsArea extends StatefulWidget {
  const FallingOptionsArea({
    super.key,
    required this.optionIndices,
    required this.itemWidths,
    required this.maxBubbleWidth,
    required this.textForOption,
    required this.colorForOption,
    required this.shakeCountForOption,
    required this.hiddenOptionIndices,
    required this.running,
    required this.runId,
    required this.fallDuration,
    required this.restartDelay,
    required this.onReachedEdge,
    required this.onOptionTapped,
    required this.uiConfig,
    this.width = 280,
    this.height = 360,
    this.elementSize = 60,
    this.spacing = 8,
    required this.optionKey,
    required this.floor,
    required this.floorHeight,
    required this.floorOverlap,
    required this.popOnPick,
  });

  final List<int> optionIndices;

  /// Повна ширина кожного варіанта (за індексом варіанта).
  final List<double> itemWidths;

  /// Найбільша ширина бульбашки з конфігурації (для ліміту ряду).
  final double maxBubbleWidth;

  final String Function(int optionIndex) textForOption;
  final Color Function(int optionIndex) colorForOption;

  /// Лічильник хибних спроб варіанта: зміна запускає тряску.
  final int Function(int optionIndex) shakeCountForOption;

  /// Використані та тимчасово сховані варіанти (місце зберігається).
  final Set<int> hiddenOptionIndices;

  /// Поки false, час падіння стоїть, а натискання ігноруються.
  final bool running;

  /// Зміна значення перезапускає падіння (після [restartDelay]).
  final int runId;

  /// Тривалість падіння повного блока.
  final Duration fallDuration;

  /// Скільки блок стоїть унизу перед новим падінням.
  final Duration restartDelay;

  /// Видимий низ блока торкнувся краю області.
  final VoidCallback onReachedEdge;

  /// Координати [sourceRect] глобальні; розмір відповідає масштабу.
  final void Function(int optionIndex, Rect sourceRect, Color color)
  onOptionTapped;

  final SlotAssemblyUiConfig uiConfig;
  final double width;
  final double height;

  /// Висота бульбашки без стискання.
  final double elementSize;

  /// Горизонтальна відстань між бульбашками й стартовий крок рядів.
  final double spacing;

  /// Ключ бульбашки варіанта: потрібен, щоб знайти її координати
  /// (політ при виборі з клавіатури).
  final Key Function(int optionIndex) optionKey;

  final FallingLettersFloor floor;
  final double floorHeight;
  final double floorOverlap;

  /// Чи лопаються вибрані бульбашки (режим без польоту).
  final bool popOnPick;

  @override
  State<FallingOptionsArea> createState() => _FallingOptionsAreaState();
}

class _FallingOptionsAreaState extends State<FallingOptionsArea>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late FallingBlockLayout _layout;

  Duration _lastTick = Duration.zero;

  /// Час гри: росте лише поки [FallingOptionsArea.running].
  Duration _clock = Duration.zero;

  /// Відстань від верху області до верху блока. Окремий notifier: рух
  /// зсуває шар, а не перебудовує весь віджет.
  final ValueNotifier<double> _top = ValueNotifier(0);

  /// Блок торкнувся краю й стоїть, поки батько не перезапустить падіння.
  bool _edgeReached = false;

  /// Момент (за [_clock]), коли блок повернеться нагору; null — не чекаємо.
  Duration? _restartAt;

  static const Duration _flashDuration = Duration(milliseconds: 400);

  /// Сила червоного спалаху підлоги (1 → 0) після краю.
  final ValueNotifier<double> _flash = ValueNotifier(0);
  Duration? _flashStart;

  /// Лінія зіткнення вища за низ області на висоту підлоги без заходження.
  double get _collisionOffset => widget.floor == FallingLettersFloor.none
      ? 0
      : widget.floorHeight - widget.floorOverlap;

  /// Висота, у межах якої падає блок.
  double get _playHeight => widget.height - _collisionOffset;

  bool get _isFalling => !_edgeReached && _restartAt == null;

  @override
  void initState() {
    super.initState();

    _layout = _createLayout();
    _ticker = createTicker(_onTick);

    if (widget.running) _ticker.start();
  }

  @override
  void didUpdateWidget(covariant FallingOptionsArea oldWidget) {
    super.didUpdateWidget(oldWidget);

    _layout = _createLayout();

    if (widget.runId != oldWidget.runId) {
      // Новий запуск: блок ще трохи стоїть унизу, потім повертається нагору.
      _edgeReached = false;
      _restartAt = _clock + widget.restartDelay;
    }

    if (widget.running != oldWidget.running) {
      if (widget.running) {
        if (!_ticker.isActive) {
          // Тікер стартує з нуля, тож відлік різниці теж.
          _lastTick = Duration.zero;
          _ticker.start();
        }
      } else {
        _ticker.stop();
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _top.dispose();
    _flash.dispose();
    super.dispose();
  }

  FallingBlockLayout _createLayout() => FallingBlockLayout.fit(
    optionIndices: widget.optionIndices,
    baseWidths: widget.itemWidths,
    baseHeight: widget.elementSize,
    spacing: widget.spacing,
    baseRowSpacing: widget.spacing,
    areaWidth: widget.width,
    areaHeight: _playHeight,
    maxWidth: widget.maxBubbleWidth,
  );

  void _updateFlash() {
    final start = _flashStart;
    if (start == null) return;

    final t = (_clock - start).inMicroseconds / _flashDuration.inMicroseconds;

    if (t >= 1) {
      _flashStart = null;
      _flash.value = 0;
      return;
    }

    _flash.value = 1 - t;
  }

  void _onTick(Duration elapsed) {
    final delta = elapsed - _lastTick;
    _lastTick = elapsed;

    if (!widget.running) return;

    _clock += delta;
    _updateFlash();

    final restartAt = _restartAt;

    if (restartAt != null) {
      if (_clock < restartAt) return;

      _restartAt = null;
      _top.value = 0;
      return;
    }

    if (_edgeReached) return;

    final velocity = _layout.velocity(
      areaHeight: _playHeight,
      fallDuration: widget.fallDuration,
    );

    if (velocity <= 0) return;

    final edgeTop = _layout.edgeTop(
      areaHeight: _playHeight,
      hiddenIndices: widget.hiddenOptionIndices,
    );

    final top = _top.value + velocity * delta.inMicroseconds / 1e6;

    if (top >= edgeTop) {
      _top.value = edgeTop;
      _edgeReached = true;
      _flashStart = _clock;
      _flash.value = 1;

      widget.onReachedEdge();
      return;
    }

    _top.value = top;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _layout.rows;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _top,
                // Блок у власному шарі: зсувається як готова текстура.
                child: RepaintBoundary(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var row = 0; row < rows.length; row++) ...[
                        if (row > 0) SizedBox(height: _layout.rowSpacing),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (
                                var column = 0;
                                column < rows[row].length;
                                column++
                              ) ...[
                                if (column > 0) SizedBox(width: widget.spacing),
                                _buildBubble(rows[row][column]),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, _top.value),
                  child: child,
                ),
              ),
            ),
            if (widget.floor != FallingLettersFloor.none)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: widget.floorHeight,
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _flash,
                    builder: (context, _) {
                      final colors = Theme.of(context).colorScheme;

                      return CustomPaint(
                        painter: FallingLettersFloorPainter(
                          floor: widget.floor,
                          color: widget.floor == FallingLettersFloor.spikes
                              ? colors.outline
                              : Color.lerp(
                                  const Color(0xFF8D6E63),
                                  colors.surface,
                                  0.1,
                                )!,
                          flashColor: colors.error,
                          flash: _flash.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(int optionIndex) {
    final bubbleColor = widget.colorForOption(optionIndex);
    final scale = _layout.scale;
    final height = _layout.elementHeight;
    final width = widget.itemWidths[optionIndex] * scale;

    return SizedBox(
      key: widget.optionKey(optionIndex),
      width: width,
      height: height,
      child: Builder(
        builder: (bubbleContext) {
          final errorColor = Theme.of(bubbleContext).colorScheme.error;

          return PopOnHide(
            hidden: widget.hiddenOptionIndices.contains(optionIndex),
            pop: widget.popOnPick,
            child: ShakeOnTrigger(
              trigger: widget.shakeCountForOption(optionIndex),
              builder: (_, flash) => FallingOptionBubble(
                text: widget.textForOption(optionIndex),
                color: Color.lerp(bubbleColor, errorColor, flash)!,
                size: height,
                width: width,
                // Шрифт стискається разом із бульбашкою.
                fontSizeFactor: widget.uiConfig.bubbleFontSizeFactor * scale,
                onTap: () {
                  // Унизу та під час паузи блок не реагує на натискання.
                  if (!widget.running ||
                      !_isFalling ||
                      widget.hiddenOptionIndices.contains(optionIndex)) {
                    return;
                  }

                  final renderObject = bubbleContext.findRenderObject();

                  if (renderObject is! RenderBox ||
                      !renderObject.hasSize ||
                      !renderObject.attached) {
                    return;
                  }

                  final sourceRect =
                      renderObject.localToGlobal(Offset.zero) &
                      renderObject.size;

                  // У палітру йде початковий колір, а не підфарбований.
                  widget.onOptionTapped(optionIndex, sourceRect, bubbleColor);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
