import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../domain/evaluation/accuracy_result.dart';
import '../../../domain/results/task_result.dart';
import '../../../domain/task_data/falling_letters_config.dart';
import '../../../domain/task_data/slot_assembly_ui_config.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/tasks/interactions/slot_assembly_interaction.dart';
import '../../../domain/tasks/interactions/slot_assembly_interaction_mode.dart';
import '../../../domain/tasks/keyboard/key_matcher.dart';
import '../../../domain/tasks/slot_assembly_task.dart';
import '../../../domain/tasks/task_answer_state.dart';
import '../shared/task_audio_widget.dart';
import '../shared/task_interaction_layout.dart';
import 'bubble_color_palette.dart';
import 'bubble_geometry.dart';
import 'bubble_sizing.dart';
import 'falling_option_bubble.dart';
import 'falling_options_area.dart';
import 'pop_on_hide.dart';
import 'read_aloud_sequence.dart';
import 'shake_on_trigger.dart';
import 'slot_assembly_audio.dart';
import 'slot_assembly_content.dart';
import 'slot_assembly_flight_animation.dart';
import 'slot_assembly_geometry.dart';
import 'slot_assembly_options.dart';
import 'slot_assembly_slots.dart';
import 'slot_assembly_state.dart';
import 'slot_assembly_typing.dart';

class SlotAssemblyTaskWidget<TOption> extends StatefulWidget {
  const SlotAssemblyTaskWidget({
    super.key,
    required this.task,
    required this.result,
    required this.onTaskAnswered,
    required this.onAccuracyChanged,
    this.interactionScrollable = false,
    this.onCorrectSlotFilled,
    required this.onIncorrectAttempt,
    this.onElementReachedEdge,
    this.showSlotHints,
    this.paused = false,
    this.onReadAloudChanged,
  });

  final SlotAssemblyTask<TOption> task;
  final TaskResult<List<TOption>, List<TOption>>? result;
  final ValueChanged<TaskResult<List<TOption>, List<TOption>>> onTaskAnswered;
  final ValueChanged<AccuracyResult> onAccuracyChanged;
  final bool interactionScrollable;
  final ValueChanged<int>? onCorrectSlotFilled;
  final bool Function() onIncorrectAttempt;
  final VoidCallback? onElementReachedEdge;

  /// Ручне перемикання підказок у слотах (бліді/яскраві елементи).
  /// null — береться значення з task.uiConfig.showSlotHints.
  final bool? showSlotHints;

  /// Поки true (діалог виходу), падіння стоїть, а натискання ігноруються.
  final bool paused;

  /// true: почалося озвучення, false: закінчилося.
  final ValueChanged<bool>? onReadAloudChanged;

  @override
  State<SlotAssemblyTaskWidget<TOption>> createState() =>
      _SlotAssemblyTaskWidgetState<TOption>();
}

class _SlotAssemblyTaskWidgetState<TOption>
    extends State<SlotAssemblyTaskWidget<TOption>> {
  late SlotAssemblyState<TOption> _state;
  final Set<int> _flyingOptionIndices = {};
  final Set<int> _temporarilyHiddenFallingOptions = {};

  /// Розмір області падіння (до масштабування FittedBox).
  static const double _fallingAreaWidth = 280;
  static const double _fallingAreaHeight = 360;

  bool _isFlying = false;
  SlotAssemblyTyping? _typing;

  TOption? _activeAudioOption;
  final SlotAssemblyAudio _audio = SlotAssemblyAudio();

  late List<GlobalKey> _slotKeys;

  bool _isFinishing = false;

  late List<GlobalKey> _optionKeys;

  final GlobalKey<SlotAssemblyFlightAnimationState> _flightAnimationKey =
      GlobalKey<SlotAssemblyFlightAnimationState>();

  final BubbleColorPalette _bubbleColorPalette = BubbleColorPalette();

  /// Номер запуску падіння; зміна перезапускає блок.
  int _fallRunId = 0;

  /// Блок досяг краю під час польоту: після польоту — новий запуск без штрафу.
  bool _edgeDuringFlight = false;

  /// Лічильники хибних спроб за індексом варіанта: зміна запускає тряску.
  final Map<int, int> _shakeCounts = {};

  /// Слоти, що блимають червоним, і лічильник, який перезапускає блимання.
  Set<int> _flashSlots = const {};
  int _flashToken = 0;

  /// Виміряні ширини бульбашок і ключ (завдання, масштаб тексту), за яким
  /// їх виміряно: змінився ключ — міряємо наново.
  List<double>? _bubbleWidthsCache;
  (Object, double, double)? _bubbleWidthsKey;

  /// Ширина області падіння на поточній розкладці (для обмеження бульбашок).
  double? _fallingAreaWidthNow;

  ReadAloudSequence? _readAloud;
  Set<int> _highlightSlots = const {};

  /// Окремі плеєри для озвучення: індекс слота, останній для слова.
  final Map<int, AudioPlaybackController> _readers = {};

  AudioPlaybackController _readerFor(int index) =>
      _readers.putIfAbsent(index, AudioPlaybackController.new);

  /// Ширини бульбашок у порядку варіантів. Без розтягування це кола.
  List<double> get _bubbleWidths {
    final config = widget.task.uiConfig;
    final options = widget.task.options;
    final expands = config.bubbleExpandsHorizontally;

    // У режимі падіння бульбашка не ширша за область падіння.
    final areaWidth = _fallingAreaWidthNow ?? _fallingAreaWidth;
    final maxWidth =
        _fallingElementsEnabled && config.bubbleMaxWidth > areaWidth
        ? areaWidth
        : config.bubbleMaxWidth;

    final scale = expands && _bubbleTextScaler == null
        ? MediaQuery.textScalerOf(context).scale(1)
        : 1.0;

    final key = (widget.task, scale, maxWidth);

    if (_bubbleWidthsKey != key) {
      _bubbleWidthsCache = expands
          ? BubbleWidths.compute(
              textWidths: BubbleSizing.measureTexts(
                context,
                [for (final option in options) _displayText(option)],
                config.bubbleFontSizeFactor,
                textScaler: _bubbleTextScaler,
              ),
              height: _bubbleSize,
              maxWidth: maxWidth,
              uniform:
                  config.bubbleWidthMode == SlotAssemblyBubbleWidthMode.uniform,
            )
          : List.filled(options.length, _bubbleSize);

      _bubbleWidthsKey = key;
    }

    return _bubbleWidthsCache!;
  }

  FallingEdgeBehavior get _edgeBehavior =>
      _pressMode?.edgeBehavior ?? FallingEdgeBehavior.failAndRestart;

  double get _bubbleSize => widget.task.uiConfig.bubbleHeight;

  bool get _showSlotHints =>
      widget.showSlotHints ?? widget.task.uiConfig.showSlotHints;

  bool get _isAnswered => widget.result?.isAnswered ?? false;

  SlotAssemblyInteraction get _interaction =>
      widget.task.interaction as SlotAssemblyInteraction;

  SlotAssemblyInteractionMode get _interactionMode => _interaction.mode;

  PressForSlotInteractionMode? get _pressMode {
    final mode = _interactionMode;
    return mode is PressForSlotInteractionMode ? mode : null;
  }

  bool get _fallingElementsEnabled =>
      _pressMode?.fallingElementsEnabled ?? false;

  bool get _flightAnimationEnabled =>
      _pressMode?.flightAnimationEnabled ?? false;

  bool get _isPressInteraction => _pressMode != null;

  bool get _isDragInteraction => _interactionMode is DragToSlotInteractionMode;

  DragToSlotInteractionMode? get _dragMode {
    final interaction = widget.task.interaction;

    if (interaction is! SlotAssemblyInteraction) {
      return null;
    }

    final mode = interaction.mode;

    return mode is DragToSlotInteractionMode ? mode : null;
  }

  TextScaler? get _bubbleTextScaler =>
      widget.task.uiConfig.slotMatchesBubble ? TextScaler.noScaling : null;

  Future<void>? _pendingPop;

  @override
  void initState() {
    super.initState();

    _resetSlots();

    _optionKeys = List.generate(widget.task.options.length, (_) => GlobalKey());

    _slotKeys = List.generate(
      widget.task.correctAnswers.length,
      (_) => GlobalKey(),
    );
    _rebuildTyping();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    _readAloud?.skip();
    _audio.dispose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SlotAssemblyTaskWidget<TOption> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.task != widget.task) {
      _optionKeys = List.generate(
        widget.task.options.length,
        (_) => GlobalKey(),
      );

      _slotKeys = List.generate(
        widget.task.correctAnswers.length,
        (_) => GlobalKey(),
      );

      _resetSlots();
      _rebuildTyping();
      _activeAudioOption = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallingEnabled = _fallingElementsEnabled;

    final layout = TaskInteractionLayout(
      scrollable: widget.interactionScrollable,
      alignment: Alignment.topCenter,
      // Вміст сам займає доступний простір, FittedBox не потрібен.
      fillAvailableSpace: true,
      content: fallingEnabled
          ? _buildFallingContent()
          : SizedBox.expand(
              child: Column(
                children: [
                  _buildFlightAnimation(),
                  Align(alignment: Alignment.topCenter, child: _buildOptions()),
                  const Spacer(),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: LayoutBuilder(
                      builder: (context, constraints) => UnconstrainedBox(
                        constrainedAxis: Axis.vertical,
                        child: _buildSlots(
                          maxWidth: constraints.hasBoundedWidth
                              ? constraints.maxWidth
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );

    final reading = _readAloud;

    return Stack(
      fit: StackFit.passthrough,
      children: [
        layout,
        if (reading != null) ...[
          Positioned(left: 0, top: 0, child: _buildReaders()),
          // Дотик пропускає озвучення.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: reading.skip,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReaders() {
    final contents = [
      for (final answer in widget.task.correctAnswers)
        SlotAssemblyAudio.audioFor(answer),
      widget.task.readAloud?.wordAudio,
    ];

    return Offstage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < contents.length; i++)
            if (contents[i] case final audio?)
              TaskAudioWidget(
                content: audio,
                interactive: false,
                showIcon: false,
                controller: _readerFor(i),
              ),
        ],
      ),
    );
  }

  Future<void> _runReadAloud() async {
    final count = widget.task.correctAnswers.length;

    final sequence = ReadAloudSequence(
      slotCount: count,
      playSlot: (slot) => _readerFor(slot).playAndWait(),
      // Один склад без аудіо слова: озвучуємо сам склад.
      playWord: () => _readerFor(
        count == 1 && widget.task.readAloud?.wordAudio == null ? 0 : count,
      ).playAndWait(),
      onHighlight: (slots) {
        if (mounted) setState(() => _highlightSlots = slots);
      },
    );

    setState(() => _readAloud = sequence);

    // Плеєри зʼявляються в дереві лише після кадру.
    await WidgetsBinding.instance.endOfFrame;
    await sequence.run();

    if (mounted) setState(() => _readAloud = null);
  }

  Widget _buildFlightAnimation() {
    return SlotAssemblyFlightAnimation(
      key: _flightAnimationKey,
      duration: _pressMode?.flightDuration ?? const Duration(milliseconds: 700),
    );
  }

  void _resetSlots() {
    _pendingPop = null;
    _state = SlotAssemblyState<TOption>(
      options: widget.task.options,
      correctAnswers: widget.task.correctAnswers,
      requiresSequentialSelection: _interaction.requiresSequentialSelection,
    );

    _activeAudioOption = null;
    _temporarilyHiddenFallingOptions.clear();
    _edgeDuringFlight = false;
    _flashSlots = const {};
  }

  /// Обробляє вибір варіанта в режимі натискання.
  void _onOptionSelected(int optionIndex, {bool playAudio = true}) {
    if (_isAnswered || _isFinishing || _state.isOptionUsed(optionIndex)) {
      return;
    }

    if (playAudio) {
      _playOptionAudio(optionIndex);
    }

    final nextEmptySlot = _state.nextEmptySlot;
    if (nextEmptySlot == null) return;

    final targetSlot = _state.findTargetSlot(optionIndex);

    if (targetSlot == null) {
      _recordIncorrectAttempt(nextEmptySlot, optionIndex: optionIndex);
      return;
    }

    _fillCorrectSlot(optionIndex, targetSlot);
  }

  /// Реєструє неправильну спробу для слота; true — ліміт помилок вичерпано.
  ///
  /// [optionIndex] — бульбашка, що трясеться; [flashSlots] — слоти, що
  /// блимають (за замовчуванням за [_slotsToFlash]).
  bool _recordIncorrectAttempt(
    int slotIndex, {
    int? optionIndex,
    Set<int>? flashSlots,
  }) {
    if (_isAnswered || _isFinishing) return true;

    setState(() {
      _state.recordIncorrectAttempt(slotIndex);

      if (optionIndex != null) {
        _shakeCounts[optionIndex] = (_shakeCounts[optionIndex] ?? 0) + 1;
      }

      _flashSlots = flashSlots ?? _slotsToFlash();
      _flashToken++;
    });

    final limitReached = widget.onIncorrectAttempt();

    // Ліміт вичерпано: сторінка завершує тему, взаємодію зупиняємо
    // (падіння теж, щоб не було зайвих спроб і звуків).
    if (limitReached && mounted) {
      setState(() => _isFinishing = true);
    }

    return limitReached;
  }

  /// Спільна логіка правильного заповнення слота для натискання та перетягування.
  void _fillCorrectSlot(int optionIndex, int targetSlot) {
    if (_isAnswered ||
        _isFinishing ||
        !_state.canPlace(optionIndex, targetSlot)) {
      return;
    }

    setState(() => _state.place(optionIndex, targetSlot));

    widget.onCorrectSlotFilled?.call(_state.correctSlotsCount);
    _notifyAccuracy();

    if (_state.isComplete) {
      unawaited(_finishTask());
    }
  }

  /// Обробляє перетягування варіанта в конкретний слот.
  void _onOptionDropped(int optionIndex, int targetSlot, Offset dropOffset) {
    if (!_isDragInteraction || _isAnswered || _isFinishing) return;

    switch (_state.classifyDrop(optionIndex, targetSlot)) {
      case DropOutcome.ignored:
        return;
      case DropOutcome.incorrect:
        _recordIncorrectAttempt(
          targetSlot,
          optionIndex: optionIndex,
          flashSlots: {targetSlot},
        );
        return;
      case DropOutcome.correct:
        _playOptionAudio(optionIndex);
        // До заповнення: останній слот одразу запускає _finishTask.
        _pendingPop = showPopOverlay(
          context,
          globalRect:
              dropOffset & Size(_bubbleWidths[optionIndex], _bubbleSize),
          startScale: _dragMode?.dragScale ?? 1.0,
          child: _buildBubble(optionIndex),
        );
        _fillCorrectSlot(optionIndex, targetSlot);
        return;
    }
  }

  void _notifyAccuracy() => widget.onAccuracyChanged(_state.accuracy);

  Future<void> _finishTask() async {
    if (_isAnswered || _isFinishing) return;

    _isFinishing = true;

    final answer = _state.answer;

    final checkedResult = widget.task.checkAnswer(answer);

    final result = TaskResult<List<TOption>, List<TOption>>(
      state: checkedResult.state,
      selectedAnswer: checkedResult.selectedAnswer,
      solution: checkedResult.solution,
      accuracy: _state.accuracy,
    );

    final readAloud =
        widget.task.readAloud != null &&
        result.state == TaskAnswerState.correct;

    // Час зупиняється ще до кінця звуку останнього складу.
    if (readAloud) widget.onReadAloudChanged?.call(true);

    final playback = _audio.takePendingPlayback();

    if (playback != null) {
      try {
        await playback;
      } catch (error) {
        debugPrint('Audio playback failed: $error');
      }
    }

    await _pendingPop;

    if (!mounted) return;

    if (readAloud) {
      await _runReadAloud();

      // Поки відкрито діалог виходу, далі не переходимо.
      while (mounted && widget.paused) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }

      if (!mounted) return;

      widget.onReadAloudChanged?.call(false);
    }

    widget.onTaskAnswered(result);
  }

  Widget _buildSlots({double? maxWidth}) {
    _syncTyping();
    final typing = _typing;
    return SlotAssemblySlots(
      slotKeys: _slotKeys,
      uiConfig: widget.task.uiConfig,
      contents: [
        for (final optionIndex in _state.slotOptionIndices)
          optionIndex == null ? null : widget.task.options[optionIndex],
      ],
      correctAnswers: widget.task.correctAnswers,
      dragEnabled: _isDragInteraction && !_isAnswered && !_isFinishing,
      onOptionDropped: _onOptionDropped,
      showHints: _showSlotHints,
      flashSlots: _flashSlots,
      flashToken: _flashToken,
      maxWidth: maxWidth,
      typingSlot: typing == null ? null : _state.nextEmptySlot,
      typedText: typing?.typedText ?? '',
      highlightSlots: _highlightSlots,
    );
  }

  Widget _buildOptions() {
    return SlotAssemblyOptions(
      itemWidths: _bubbleWidths,
      maxRowWidth: BubbleRowPacker.rowLimit(
        maxWidth: widget.task.uiConfig.bubbleMaxWidth,
        height: _bubbleSize,
        spacing: AppSpacing.md,
      ),
      spacing: AppSpacing.md,
      popOnPick: _isPressInteraction && !_flightAnimationEnabled,
      isOptionVisible: (index) =>
          !_state.isOptionUsed(index) && !_flyingOptionIndices.contains(index),
      optionKey: (index) => _optionKeys[index],
      optionBuilder: _buildOptionButton,
    );
  }

  String _displayText(Object? value) => SlotAssemblyContent.text(value);

  bool get _interactionLocked => _isAnswered || _isFinishing;

  Widget _buildBubble(
    int index, {
    VoidCallback? onPointerDown,
    VoidCallback? onTap,
    double flash = 0,
  }) {
    final baseColor = _bubbleColorPalette.colorFor(index);
    final errorColor = Theme.of(context).colorScheme.error;

    return FallingOptionBubble(
      text: _displayText(widget.task.options[index]),
      color: Color.lerp(baseColor, errorColor, flash)!,
      size: _bubbleSize,
      width: _bubbleWidths[index],
      fontSizeFactor: widget.task.uiConfig.bubbleFontSizeFactor,
      onPointerDown: onPointerDown,
      onTap: onTap ?? () {},
      textScaler: _bubbleTextScaler,
    );
  }

  Widget _buildDraggable(int index, {double flash = 0}) {
    return Draggable<int>(
      data: index,
      maxSimultaneousDrags: _interactionLocked ? 0 : 1,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: _dragMode?.dragScale ?? 1.0,
          child: _buildBubble(index),
        ),
      ),
      childWhenDragging: SizedBox(
        width: _bubbleWidths[index],
        height: _bubbleSize,
      ),
      child: _buildBubble(
        index,
        flash: flash,
        onPointerDown: _interactionLocked ? null : () => _audio.toggle(index),
      ),
    );
  }

  Widget _buildOptionButton(int index) {
    final option = widget.task.options[index];
    final audio = SlotAssemblyAudio.audioFor(option);

    final child = ShakeOnTrigger(
      trigger: _shakeCounts[index] ?? 0,
      builder: (_, flash) => _isDragInteraction
          ? _buildDraggable(index, flash: flash)
          : _buildBubble(
              index,
              flash: flash,
              onTap: _isAnswered
                  ? null
                  : () {
                      if (_isPressInteraction) {
                        unawaited(_onStaticOptionTapped(index));
                      }
                    },
            ),
    );

    if (audio == null) return child;

    return TaskAudioWidget(
      content: audio,
      isActive: _activeAudioOption == option,
      interactive: false,
      showIcon: false,
      onCompleted: () {
        if (!mounted || _activeAudioOption != option) return;
        setState(() => _activeAudioOption = null);
      },
      controller: _audio.controllerFor(index),
      child: child,
    );
  }

  Future<void> _onFallingOptionTapped(
    int optionIndex,
    Rect sourceRect,
    Color bubbleColor,
  ) async {
    if (!mounted ||
        _isAnswered ||
        _isFinishing ||
        _isFlying ||
        _temporarilyHiddenFallingOptions.contains(optionIndex) ||
        _state.isOptionUsed(optionIndex)) {
      return;
    }

    final targetSlot = _state.findTargetSlot(optionIndex);

    if (targetSlot == null) {
      // Хибний варіант не ховаємо: бульбашка трясеться на місці.
      _onOptionSelected(optionIndex);
      return;
    }

    setState(() {
      _temporarilyHiddenFallingOptions.add(optionIndex);
    });

    if (_flightAnimationEnabled) {
      // Навіть якщо анімація не відбулася, правильну відповідь не втрачаємо.
      await _animateOptionToSlot(
        optionIndex: optionIndex,
        targetSlot: targetSlot,
        sourceRect: sourceRect,
        color: bubbleColor,
      );

      if (!mounted || _isAnswered || _isFinishing) return;
    }

    _onOptionSelected(optionIndex);

    if (!mounted) return;

    setState(() {
      _temporarilyHiddenFallingOptions.remove(optionIndex);
    });

    _resolveEdgeDuringFlight();
  }

  /// Блок досяг краю.
  void _onFallingReachedEdge() {
    if (!mounted || _isAnswered || _isFinishing) return;

    // Дитина натиснула вчасно: штрафу немає, перезапуск після польоту.
    if (_isFlying) {
      _edgeDuringFlight = true;
      return;
    }

    switch (_edgeBehavior) {
      case FallingEdgeBehavior.endTopic:
        widget.onElementReachedEdge?.call();

      case FallingEdgeBehavior.failAndRestart:
        final slot = _state.nextEmptySlot;
        if (slot == null) return;

        if (!_recordIncorrectAttempt(slot)) {
          _restartFalling();
        }
    }
  }

  /// Перезапуск після краю, якого блок досяг під час польоту.
  void _resolveEdgeDuringFlight() {
    if (!_edgeDuringFlight) return;

    _edgeDuringFlight = false;

    if (!mounted || _isAnswered || _isFinishing || _state.isComplete) return;

    _restartFalling();
  }

  void _restartFalling() {
    if (!mounted) return;

    setState(() => _fallRunId++);
  }

  Widget _buildFallingArea({required double width, required double height}) {
    return FallingOptionsArea(
      optionIndices: [for (var i = 0; i < widget.task.options.length; i++) i],
      itemWidths: _bubbleWidths,
      maxBubbleWidth: widget.task.uiConfig.bubbleMaxWidth,
      width: width,
      height: height,
      textForOption: (index) => _displayText(widget.task.options[index]),
      colorForOption: _bubbleColorPalette.colorFor,
      shakeCountForOption: (index) => _shakeCounts[index] ?? 0,
      uiConfig: widget.task.uiConfig,
      elementSize: _bubbleSize,
      hiddenOptionIndices: {
        ..._state.usedOptionIndices,
        ..._temporarilyHiddenFallingOptions,
      },
      running: !_isAnswered && !_isFinishing && !widget.paused,
      runId: _fallRunId,
      fallDuration: _pressMode?.fallingDuration ?? const Duration(seconds: 10),
      restartDelay:
          _pressMode?.edgeRestartDelay ?? const Duration(milliseconds: 600),
      onReachedEdge: _onFallingReachedEdge,
      onOptionTapped: _onFallingOptionTapped,
      optionKey: (index) => _optionKeys[index],
      floor: _pressMode?.floor ?? FallingLettersFloor.none,
      floorHeight: _pressMode?.floorHeight ?? 20,
      floorOverlap: _pressMode?.floorOverlap ?? 5,
      popOnPick: !_flightAnimationEnabled,
    );
  }

  Rect? _getSlotRect(int slotIndex) {
    if (slotIndex < 0 || slotIndex >= _slotKeys.length) return null;

    return globalRectOfKey(_slotKeys[slotIndex]);
  }

  Future<bool> _animateOptionToSlot({
    required int optionIndex,
    required int targetSlot,
    required Rect sourceRect,
    required Color color,
  }) async {
    final targetGlobalRect = _getSlotRect(targetSlot);

    if (targetGlobalRect == null) {
      return false;
    }

    final rects = computeFlightRects(
      context,
      sourceRect: sourceRect,
      targetRect: targetGlobalRect,
    );

    if (rects == null) {
      return false;
    }

    _isFlying = true;

    try {
      final animation = _flightAnimationKey.currentState;

      if (animation == null) {
        return false;
      }

      return await animation.animate(
        startRect: rects.start,
        endRect: rects.end,
        text: _displayText(widget.task.options[optionIndex]),
        color: color,
        fontSizeFactor: widget.task.uiConfig.bubbleFontSizeFactor,
        textScaler: _bubbleTextScaler,
      );
    } finally {
      if (mounted) {
        _isFlying = false;
      }
    }
  }

  Widget _buildAudioControllerHosts() {
    return Offstage(
      offstage: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < widget.task.options.length; index++)
            if (SlotAssemblyAudio.audioFor(widget.task.options[index])
                case final audio?)
              TaskAudioWidget(
                content: audio,
                interactive: false,
                showIcon: false,
                isActive: false,
                controller: _audio.controllerFor(index),
              ),
        ],
      ),
    );
  }

  Rect? _getOptionRect(int optionIndex) {
    if (optionIndex < 0 || optionIndex >= _optionKeys.length) return null;

    return globalRectOfKey(_optionKeys[optionIndex]);
  }

  void _playOptionAudio(int optionIndex) {
    _audio.play(optionIndex, widget.task.options[optionIndex]);
  }

  Future<void> _onStaticOptionTapped(int optionIndex) async {
    if (!_isPressInteraction ||
        _isAnswered ||
        _isFinishing ||
        _isFlying ||
        _state.isOptionUsed(optionIndex)) {
      return;
    }
    // Аудіо запускається одразу після натискання.
    _playOptionAudio(optionIndex);

    final targetSlot = _state.findTargetSlot(optionIndex);
    // Для неправильної відповіді зберігаємо попередню поведінку.
    if (targetSlot == null) {
      _onOptionSelected(optionIndex, playAudio: false);
      return;
    }
    // Без анімації заповнюємо слот одразу.
    if (!_flightAnimationEnabled) {
      _onOptionSelected(optionIndex, playAudio: false);
      return;
    }

    final sourceRect = _getOptionRect(optionIndex);
    // Якщо координати недоступні, не блокуємо відповідь.
    if (sourceRect == null) {
      _onOptionSelected(optionIndex, playAudio: false);
      return;
    }

    setState(() {
      _flyingOptionIndices.add(optionIndex);
    });

    final completed = await _animateOptionToSlot(
      optionIndex: optionIndex,
      targetSlot: targetSlot,
      sourceRect: sourceRect,
      color: _bubbleColorPalette.colorFor(optionIndex),
    );

    if (!mounted) return;

    setState(() {
      _flyingOptionIndices.remove(optionIndex);
    });

    if (!completed ||
        _isAnswered ||
        _isFinishing ||
        _state.isOptionUsed(optionIndex)) {
      return;
    }
    // Фіксуємо відповідь лише після завершення польоту.
    _onOptionSelected(optionIndex, playAudio: false);
  }

  /// Слоти, що блимають після хибної спроби без конкретного слота
  /// (натискання, край): у послідовному режимі лише наступний порожній,
  /// інакше всі порожні.
  Set<int> _slotsToFlash() {
    final next = _state.nextEmptySlot;
    if (next == null) return const {};

    if (_interaction.requiresSequentialSelection) return {next};

    final slots = _state.slotOptionIndices;

    return {
      for (var i = 0; i < slots.length; i++)
        if (slots[i] == null) i,
    };
  }

  Widget _buildFallingContent() {
    // Прокручуваний макет: висота необмежена, область фіксованого розміру.
    if (widget.interactionScrollable) {
      _fallingAreaWidthNow = _fallingAreaWidth;

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFlightAnimation(),
          _buildFallingArea(
            width: _fallingAreaWidth,
            height: _fallingAreaHeight,
          ),
          _buildAudioControllerHosts(),
          const SizedBox(height: AppSpacing.md),
          _buildSlots(maxWidth: _fallingAreaWidth),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        _fallingAreaWidthNow = width;

        return SizedBox.expand(
          child: Column(
            children: [
              _buildFlightAnimation(),
              // Область бере висоту, що лишилася після слотів.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, area) => Align(
                    alignment: Alignment.topCenter,
                    child: _buildFallingArea(
                      width: width,
                      height: area.maxHeight,
                    ),
                  ),
                ),
              ),
              _buildAudioControllerHosts(),
              const SizedBox(height: AppSpacing.md),
              _buildSlots(maxWidth: width),
            ],
          ),
        );
      },
    );
  }

  void _rebuildTyping() {
    final config = _pressMode?.keyboard;

    if (config == null) {
      _typing = null;
      return;
    }

    _typing = SlotAssemblyTyping(
      KeyMatcher(
        config.language,
        caseSensitive: config.caseSensitive,
        targets: [
          for (final answer in widget.task.correctAnswers)
            if (answer is TextContent) answer.text,
        ],
      ),
    );
  }

  /// Текст, який треба набрати для слота (лише текстові варіанти).
  String? _typingTextFor(int? slot) {
    if (slot == null) return null;

    final answer = widget.task.correctAnswers[slot];
    return answer is TextContent ? answer.text : null;
  }

  /// Синхронізує буфер з поточним слотом: після заповнення слота
  /// (мишею чи клавіатурою) буфер скидається.
  void _syncTyping() {
    final slot = _state.nextEmptySlot;
    _typing?.syncTarget(slot, _typingTextFor(slot));
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (_typing == null || !mounted) return false;
    if (_interactionLocked || _isFlying || widget.paused) return false;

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

    return _handleTypedChar(char);
  }

  /// Обробляє символ; true — клавішу використано (пробіл не натисне кнопку).
  bool _handleTypedChar(String char) {
    final typing = _typing!;
    final slot = _state.nextEmptySlot;
    if (slot == null) return false;

    _syncTyping();

    switch (typing.press(char)) {
      case TypingResult.progress:
        setState(() {});
        return true;

      case TypingResult.complete:
        final option = _state.findOptionForSlot(slot);
        typing.reset();
        setState(() {});

        if (option != null) _selectByKeyboard(option);
        return true;

      case TypingResult.wrong:
        // Бульбашку ніхто не натискав, тож блимає лише слот.
        _recordIncorrectAttempt(slot, flashSlots: {slot});
        return true;

      case TypingResult.wrongCase:
        return true;

      case TypingResult.foreign:
      case TypingResult.noTarget:
        return false;
    }
  }

  /// Вибір варіанта, набраного з клавіатури: як натискання на бульбашку.
  void _selectByKeyboard(int optionIndex) {
    if (!_fallingElementsEnabled) {
      unawaited(_onStaticOptionTapped(optionIndex));
      return;
    }

    final rect = _getOptionRect(optionIndex);

    if (rect == null) {
      _onOptionSelected(optionIndex);
      return;
    }

    unawaited(
      _onFallingOptionTapped(
        optionIndex,
        rect,
        _bubbleColorPalette.colorFor(optionIndex),
      ),
    );
  }
}
