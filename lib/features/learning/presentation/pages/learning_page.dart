import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extension.dart';
import '../../../../core/preferences/app_preferences.dart';
import '../../../../core/preferences/preferences_provider.dart';
import '../../../../core/services/audio/audio_service.dart';
import '../../../../core/services/audio/audio_service_provider.dart';
import '../../../../core/ui/kids_ui_controller.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../routing/app_router.dart';
import '../../../../routing/app_routes.dart';
import '../../data/learning_content.dart';
import '../../domain/attempts/attempt_task.dart';
import '../../domain/attempts/topic_attempt.dart';
import '../../domain/attempts/topic_attempt_generator.dart';
import '../../domain/attempts/topic_attempt_result.dart';
import '../../domain/attempts/topic_completion_reason.dart';
import '../../domain/evaluation/accuracy_result.dart';
import '../../domain/evaluation/evaluation_calculator.dart';
import '../../domain/evaluation/grade_scale.dart';
import '../../domain/evaluation/saved_streak.dart';
import '../../domain/evaluation/streak_progress.dart';
import '../../domain/results/task_result.dart';
import '../../domain/results/topic_result.dart';
import '../../domain/results/topic_result_updater.dart';
import '../../domain/tasks/memory_task.dart';
import '../../domain/tasks/real_time_task.dart';
import '../../domain/tasks/task_progress.dart';
import '../../domain/tasks/word_input_feedback.dart';
import '../../domain/tasks/word_input_task.dart';
import '../../domain/topic/topic.dart';
import '../../domain/topic/topic_progression_mode.dart';
import '../../domain/topic/topic_result_kind.dart';
import '../../providers/effective_grade_scale_provider.dart';
import '../../providers/learning_results_controller.dart';
import '../widgets/dashboard/failure_limit_indicator.dart';
import '../widgets/dashboard/learning_progress_indicator.dart';
import '../widgets/dashboard/streak_indicator.dart';
import '../widgets/result/kids_result_overlay.dart';
import '../widgets/shared/kids_round_button.dart';
import '../widgets/shared/task_audio_widget.dart';
import '../widgets/shared/task_callbacks.dart';
import '../widgets/shared/task_transition.dart';
import '../widgets/shared/task_widget.dart';
import '../widgets/shared/topic_layout_widget.dart';

class LearningPage extends ConsumerStatefulWidget {
  const LearningPage({
    super.key,
    required this.topicId,
    required this.exitGuard,
  });

  final String topicId;
  final LearningExitGuard exitGuard;

  @override
  ConsumerState<LearningPage> createState() => _LearningPageState();
}

class _LearningPageState extends ConsumerState<LearningPage> {
  /// Не більше за висоту dashboard.
  static const _helpButtonSize = 40.0;

  late final TopicAttempt _attempt;
  late final Topic _topic;

  final EvaluationCalculator _evaluationCalculator =
      const EvaluationCalculator();

  final TopicAttemptGenerator _attemptGenerator = TopicAttemptGenerator();

  final TopicResultUpdater _topicResultUpdater = const TopicResultUpdater();

  late final Stopwatch _stopwatch;

  final AudioPlaybackController _helpAudio = AudioPlaybackController();
  bool _helpAudioActive = false;
  bool _resumeStopwatchAfterHelp = false;

  int _failureCount = 0;

  int? get _failureLimit => _topic.automaticTermination?.failureLimit;

  AudioService get _audioService => ref.read(audioServiceProvider);

  Timer? _timer;
  Timer? _autoAdvanceTimer;

  int _completedProgressSteps = 0;
  bool _isFinishing = false;
  bool _hasSavedResult = false;

  // Результат для оверлею дитячого режиму; null — оверлей не показано.
  TopicResult? _kidsResult;

  bool get _isKidsUi => ref.read(kidsUiControllerProvider).value ?? false;

  int _targetProgress = 0;

  bool _isExitPaused = false;
  bool _resumeStopwatchAfterExit = false;

  AppPreferences? _preferences;
  bool _streakReady = false;
  int _restoredStreak = 0;

  /// Серія, що зараз у сховищі; null — нічого не збережено.
  int? _storedStreak;
  int _savedSecond = 0;

  /// Час із попередніх ігор цієї серії.
  Duration _elapsedOffset = Duration.zero;

  Duration get _elapsed => _elapsedOffset + _stopwatch.elapsed;

  bool get _pauseOnExitDialog =>
      _topic.automaticTermination?.pauseOnExitDialog ?? true;

  void _onCorrectSlotFilled(int progress) {
    if (!mounted) return;

    final addedSteps = progress - _targetProgress;
    final isRetry = _attempt.isRetryPhase;

    setState(() {
      _targetProgress = progress;
      if (addedSteps > 0 && !isRetry) {
        _completedProgressSteps += addedSteps;
      }
    });
  }

  late final MemoryTask? _endlessMemory = _findEndlessMemory();

  bool get _hasEndlessMemory => _endlessMemory != null;

  MemoryTask? _findEndlessMemory() {
    for (final attemptTask in _attempt.tasks) {
      final task = attemptTask.task;
      if (task is MemoryTask && task.isEndless) return task;
    }
    return null;
  }

  bool get _feedbackEnabled {
    return _topic.progressionMode != TopicProgressionMode.automatic;
  }

  bool _registerFailure() {
    final failureLimit = _failureLimit;

    setState(() {
      _failureCount++;
    });

    if (failureLimit == null) {
      return false;
    }

    return _failureCount >= failureLimit;
  }

  StreakProgress _streak = const StreakProgress();

  bool get _isStreakTopic => _topic.resultKind == TopicResultKind.streak;

  void _onStreakChanged(StreakProgress progress) {
    if (!mounted || _isFinishing) return;

    setState(() => _streak = progress);
  }

  @override
  void initState() {
    super.initState();

    _topic = LearningContent.getTopic(widget.topicId);
    // debugPrint('${DateTime.now()}');
    _attempt = _attemptGenerator.generate(_topic);
    // debugPrint('${DateTime.now()}');

    _streakReady = !_hasEndlessMemory;
    if (!_streakReady) unawaited(_restoreStreak());

    _stopwatch = Stopwatch()..start();

    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || _isFinishing || _isExitPaused) {
        return;
      }

      final countdown = _topic.automaticTermination?.countdown;

      if (countdown != null && _elapsed >= countdown) {
        _handleTimeExpired();
        return;
      }

      final second = _elapsed.inSeconds;
      if (_storedStreak != null && second != _savedSecond) {
        _savedSecond = second;
        _writeStreak();
      }

      setState(() {});
    });
    widget.exitGuard
      ..isKidsUi = _isKidsUi
      ..hasSavableProgress = _hasSavableProgress
      ..exitSummary = _exitSummary
      ..onExitDialogOpened = _pauseForExitDialog
      ..onExitDialogClosed = _resumeAfterExitDialog
      ..finishOnQuit = _finishOnQuit
      ..exitNote = _exitNote
      ..losesOnExit = _losesOnExit;

    if (_topic.helpAudio != null && _topic.helpAudioAutoplay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _helpAudio.toggle();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoAdvanceTimer?.cancel();
    _stopwatch.stop();
    widget.exitGuard.detach();
    _helpAudio.dispose();
    super.dispose();
  }

  int get _totalProgressSteps => totalProgressSteps(
    _attempt.firstPassTasks.map((attemptTask) => attemptTask.task),
  );

  bool _isReadingAloud = false;
  bool _resumeStopwatchAfterReading = false;

  /// Секундомір і відлік стоять, поки озвучується складене слово.
  void _onReadAloudChanged(bool reading) {
    if (!mounted || _isFinishing || reading == _isReadingAloud) return;

    if (reading) {
      _stopHelpAudio();
      _isReadingAloud = true;
      _resumeStopwatchAfterReading = _stopwatch.isRunning;
      _stopwatch.stop();
      return;
    }

    _isReadingAloud = false;
    if (_resumeStopwatchAfterReading && !_isExitPaused) _stopwatch.start();
  }

  @override
  Widget build(BuildContext context) {
    final currentTask = _attempt.currentTask;
    final result = currentTask.result;

    final isManualAnswered =
        _topic.progressionMode == TopicProgressionMode.manual &&
        currentTask.isAnswered;

    final taskWidget = TaskWidget(
      instanceKey: currentTask,
      task: currentTask.task,
      promptScrollable: _topic.layout.prompt.scrollable,
      result: result,
      feedbackEnabled: _feedbackEnabled,
      interactionScrollable: _topic.layout.interaction.scrollable,
      targetProgress: _targetProgress,
      initialStreak: _restoredStreak,
      callbacks: TaskCallbacks(
        onTaskAnswered: (result) => _onTaskAnswered(currentTask, result),
        onProgressStep: _onProgressStep,
        onCorrectPair: _onCorrectPair,
        onIncorrectPair: _onIncorrectPair,
        onIncorrectPairAttempt: _onIncorrectPairAttempt,
        onAccuracyChanged: _onAccuracyChanged,
        onCorrectSlotFilled: _onCorrectSlotFilled,
        onElementReachedEdge: _handleElementReachedEdge,
        onStreakChanged: _onStreakChanged,
        onReadAloudChanged: _onReadAloudChanged,
        onStreakCheckpoint: _saveStreak,
      ),
      paused: _isExitPaused,
    );

    final kidsUi = ref.watch(kidsUiControllerProvider).value ?? false;
    final kidsScale =
        ref.watch(effectiveGradeScaleProvider).value ?? GradeScale.emoji;

    return Stack(
      children: [
        AppScaffold(
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    Transform.translate(
                      offset: const Offset(-8, 0),
                      child: IconButton(
                        onPressed: () {
                          rootNavigatorKey.currentState?.maybePop();
                        },
                        tooltip: context.l10n.exitAction,
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: _buildProgressIndicators(isManualAnswered),
                      ),
                    ),
                    if (_topic.dashboard.showStreak) ...[
                      const SizedBox(width: 12),
                      StreakIndicator(progress: _streak),
                    ],
                    if (_topic.dashboard.showRemainingAttempts) ...[
                      const SizedBox(width: 12),
                      FailureLimitIndicator(
                        failureLimit: _failureLimit,
                        failureCount: _failureCount,
                      ),
                    ],
                    if (_topic.helpAudio != null) ...[
                      const SizedBox(width: 12),
                      TaskAudioWidget(
                        content: _topic.helpAudio!,
                        controller: _helpAudio,
                        iconColor: Theme.of(context).colorScheme.onPrimary,
                        onPlayingChanged: _onHelpAudioPlaying,
                        playIcon: Icons.question_mark_rounded,
                        stopIcon: Icons.stop_rounded,
                        size: _helpButtonSize,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: TaskTransition(
                    taskKey: currentTask,
                    child: TopicLayoutWidget(
                      layout: _topic.layout,
                      prompt: taskWidget.buildPrompt(),
                      interaction: _streakReady
                          ? taskWidget.buildInteraction()
                          : const SizedBox.shrink(),
                      dimmed: isManualAnswered,
                      promptOverlay: isManualAnswered
                          ? (kidsUi
                                ? KidsRoundButton(
                                    icon: _attempt.isFinished
                                        ? KidsButtonIcon.finish
                                        : KidsButtonIcon.next,
                                    color: KidsRoundButton.forwardColor,
                                    tooltip: _attempt.isFinished
                                        ? context.l10n.finish
                                        : context.l10n.next,
                                    size: 96,
                                    onPressed: _attempt.isFinished
                                        ? _finishAttempt
                                        : _onManualNext,
                                  )
                                : FilledButton(
                                    onPressed: _attempt.isFinished
                                        ? _finishAttempt
                                        : _onManualNext,
                                    child: Text(
                                      _attempt.isFinished
                                          ? context.l10n.finish
                                          : context.l10n.next,
                                    ),
                                  ))
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_kidsResult != null)
          Positioned.fill(
            child: KidsResultOverlay(
              result: _kidsResult!,
              scale: kidsScale,
              onContinue: _leavePage,
            ),
          ),
      ],
    );
  }

  List<Widget> _buildProgressIndicators(bool isManualAnswered) {
    final dashboard = _topic.dashboard;

    if (dashboard.showProgress && !_isStreakTopic) {
      return [
        Align(
          alignment: Alignment.center,
          child: Opacity(
            opacity: isManualAnswered ? 0.15 : 1.0,
            child: _buildProgressIndicator(showProgress: true),
          ),
        ),
      ];
    }

    if (dashboard.showTimer) {
      return [_buildProgressIndicator(showProgress: false)];
    }

    return const [];
  }

  Widget _buildProgressIndicator({required bool showProgress}) {
    return LearningProgressIndicator(
      progress: _completedProgressSteps,
      totalSteps: _totalProgressSteps,
      elapsed: _elapsed,
      maximumTime: _topic.automaticTermination?.countdown,
      showProgress: showProgress,
      showTimer: showProgress ? _topic.dashboard.showTimer : true,
      retryLabel: _attempt.isRetryPhase ? context.l10n.retryLabel : null,
    );
  }

  void _onProgressStep() {
    if (!mounted || _attempt.isRetryPhase) {
      return;
    }

    setState(() {
      _completedProgressSteps++;
    });
  }

  void _onTaskAnswered(
    AttemptTask<dynamic, dynamic> task,
    TaskResult<dynamic, dynamic> result,
  ) {
    final currentTask = _attempt.currentTask;

    if (!identical(task, currentTask) || currentTask.isAnswered) {
      return;
    }

    if (currentTask.isAnswered) {
      return;
    }
    _stopHelpAudio();

    _attempt.recordResult(result);

    if (!result.isCorrect && _registerFailure()) {
      _handleFailureLimitReached();
      return;
    }

    // Matching і SlotAssembly озвучують кожну спробу окремо
    // (_onCorrectPair/_onIncorrectPair) і самі рахують прогрес.
    if (!reportsOwnProgress(currentTask.task)) {
      _playFeedback(isCorrect: result.isCorrect);
      if (!currentTask.isRetry) _completedProgressSteps++;
    }

    switch (_topic.progressionMode) {
      case TopicProgressionMode.automatic:
        _moveAutomatically();
        return;

      case TopicProgressionMode.automaticWithFeedback:
        _showFeedbackAndAdvanceAutomatically();
        return;

      case TopicProgressionMode.manual:
        _showFeedbackAndWaitForManualNext();
        return;
    }
  }

  void _moveAutomatically() {
    if (_attempt.isFinished) {
      _markFinishing();

      _autoAdvanceTimer = Timer(
        LearningProgressIndicator.animationDuration,
        () {
          if (!mounted) {
            return;
          }

          _autoAdvanceTimer = null;
          _finishAttempt();
        },
      );

      return;
    }

    _moveToNextTask();
  }

  void _showFeedbackAndAdvanceAutomatically() {
    _stopwatch.stop();

    setState(() {});

    _autoAdvanceTimer?.cancel();

    final current = _attempt.currentTask;
    final showsCorrection =
        current.task is WordInputTask && (current.result?.isIncorrect ?? false);
    final delay = showsCorrection
        ? _topic.feedbackDuration + WordInputFeedback.correctionDelay
        : _topic.feedbackDuration;

    _autoAdvanceTimer = Timer(delay, () {
      if (!mounted) {
        return;
      }

      _autoAdvanceTimer = null;

      if (_attempt.isFinished) {
        _finishAttempt();
        return;
      }

      _moveToNextTask();
      _stopwatch.start();
    });
  }

  void _showFeedbackAndWaitForManualNext() {
    _stopwatch.stop();

    setState(() {});
  }

  void _onManualNext() {
    if (!mounted) {
      return;
    }

    _moveToNextTask();
    _stopwatch.start();
  }

  Future<void> _handleTimeExpired() async {
    if (_isFinishing) {
      return;
    }

    _markFinishing();

    _storedStreak = null;
    _writeStreak();

    if (!mounted) {
      return;
    }

    if (!_hasEndlessMemory && !_isKidsUi) {
      await _showTimeExpiredDialog();
    }

    if (!mounted) {
      return;
    }

    await _finishAttempt(
      countdownExpired: true,
      completionReason: TopicCompletionReason.timeExpired,
    );
  }

  /// Позначає завершення: зупиняє таймери та секундомір.
  void _markFinishing() {
    _stopHelpAudio();
    _isFinishing = true;

    _timer?.cancel();
    _timer = null;

    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;

    _stopwatch.stop();
  }

  /// Витрачений час, не більший за countdown теми.
  Duration get _effectiveElapsed {
    final countdown = _topic.automaticTermination?.countdown;

    if (countdown != null && _elapsed >= countdown) return countdown;

    return _elapsed;
  }

  Future<void> _showTimeExpiredDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.timeExpiredTitle),
          content: Text(context.l10n.timeExpiredMessage),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _finishAttempt({
    bool countdownExpired = false,
    TopicCompletionReason completionReason = TopicCompletionReason.completed,
  }) async {
    if (_hasSavedResult) {
      return;
    }

    _hasSavedResult = true;

    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = null;

    _stopwatch.stop();

    final elapsedTime = _effectiveElapsed;

    final topicResult = _attempt.getResult(duration: elapsedTime);

    final evaluation = _isStreakTopic
        ? null
        : _evaluationCalculator.calculate(
            topic: _topic,
            result: topicResult,
            elapsedTime: elapsedTime,
            countdownExpired: countdownExpired,
            failureCount: _failureCount,
          );

    final evaluatedResult = TopicAttemptResult(
      totalTasks: topicResult.totalTasks,
      completedTasks: topicResult.completedTasks,
      accuracy: topicResult.accuracy,
      duration: topicResult.duration,
      evaluation: evaluation,
      kind: _topic.resultKind,
      streak: _hasEndlessMemory ? _streak.best : null,
      pairsCompleted: _hasEndlessMemory ? _streak.pairs : null,
    );

    // Результат іншого виду (оцінка <-> серія) непорівнянний.
    final storedResult = ref.read(learningResultsControllerProvider)[_topic.id];
    final previousResult = storedResult?.kind == _topic.resultKind
        ? storedResult
        : null;

    final updatedResult = _topicResultUpdater.update(
      attempt: evaluatedResult,
      currentAt: DateTime.now(),
      previous: previousResult,
      completionReason: completionReason,
      failureCount: _failureCount,
    );

    final preferences = await ref.read(appPreferencesProvider.future);

    await preferences.setTopicResult(_topic.id, updatedResult);

    if (!mounted) {
      return;
    }

    ref
        .read(learningResultsControllerProvider.notifier)
        .setResult(_topic.id, updatedResult);

    // Дитячий режим: замість діалогів показуємо оверлей з результатом.
    if (_isKidsUi) {
      _markFinishing();

      // Результат уже збережено, тож системне «назад» виходить без питань.
      widget.exitGuard.allowExit = true;

      if (_isSuccessfulResult(updatedResult)) {
        _audioService.playTada();
      }

      setState(() => _kidsResult = updatedResult);
      return;
    }

    if (_hasEndlessMemory) {
      await _showEndlessResultDialog(
        previousBest: previousResult?.bestStreak ?? 0,
      );
      if (!mounted) return;
    }

    _leavePage();
  }

  /// Вихід зі сторінки після завершення теми.
  void _leavePage() {
    if (!mounted) return;

    // Нормальне завершення теми — це дозволений вихід,
    // тому confirmation через onExit показувати не потрібно.
    widget.exitGuard.allowExit = true;

    if (kIsWeb) {
      Router.neglect(context, () => context.go(AppRoutes.home));
    } else {
      context.pop();
    }
  }

  Future<void> _showEndlessResultDialog({required int previousBest}) {
    final goal = _endlessMemory?.targetStreak;
    final goalReached = goal != null && _streak.best >= goal;
    final isNewRecord = goal == null && _streak.best > previousBest;
    final record = isNewRecord ? _streak.best : previousBest;

    final l10n = context.l10n;
    final title = goalReached
        ? l10n.goalReached
        : isNewRecord
        ? l10n.newRecord
        : l10n.gameOver;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.gameStreakLine(_streak.best)),
              if (goal != null)
                Text(l10n.goalLine(goal))
              else
                Text(l10n.recordLine(record)),
              Text(l10n.pairsLine(_streak.pairs)),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _moveToNextTask() {
    if (!mounted) {
      return;
    }

    setState(() {
      _targetProgress = 0;
      _attempt.moveToNextTask();
    });
  }

  void _onCorrectPair() => _playFeedback(isCorrect: true);

  void _onIncorrectPair() => _playFeedback(isCorrect: false);

  /// Звук вдачі/невдачі, якщо режим теми передбачає фідбек.
  void _playFeedback({required bool isCorrect}) {
    if (!_feedbackEnabled) {
      return;
    }

    if (isCorrect) {
      _audioService.playSuccess();
    } else {
      _audioService.playFailure();
    }
  }

  bool _onIncorrectPairAttempt() {
    if (!mounted || _isFinishing) {
      return true;
    }

    if (_registerFailure()) {
      _handleFailureLimitReached();
      return true;
    }

    return false;
  }

  Future<void> _handleFailureLimitReached() async {
    if (_isFinishing) {
      return;
    }

    _markFinishing();

    if (!mounted) {
      return;
    }

    await _finishAttempt(
      completionReason: TopicCompletionReason.failureLimitReached,
    );
  }

  void _onAccuracyChanged(AccuracyResult accuracy) {
    if (_isFinishing) return;

    final currentTask = _attempt.currentTask;
    if (currentTask.isAnswered || !reportsOwnProgress(currentTask.task)) return;

    _attempt.updateTaskAccuracy(_attempt.currentTaskIndex, accuracy);
  }

  void _handleElementReachedEdge() {
    if (!mounted || _isFinishing) return;

    _markFinishing();

    unawaited(
      _finishAttempt(
        completionReason: TopicCompletionReason.elementReachedEdge,
      ),
    );
  }

  bool _hasSavableProgress() {
    return _hasEndlessMemory &&
        !_isFinishing &&
        !_hasSavedResult &&
        (_streak.pairs > 0 || _isStreakTopic && _restoredStreak > 0);
  }

  String? _exitSummary() {
    final l10n = context.l10n;
    final goal = _endlessMemory?.targetStreak;
    if (goal != null) return l10n.gameStreakOfGoalLine(_streak.best, goal);

    final stored = ref.read(learningResultsControllerProvider)[_topic.id];
    final previousBest = stored?.kind == _topic.resultKind
        ? stored!.bestStreak
        : 0;

    return '${l10n.gameStreakLine(_streak.best)}\n'
        '${l10n.recordLine(max(_streak.best, previousBest))}';
  }

  /// Чи треба ставити гру на паузу, поки відкрито діалог виходу.
  bool get _pausesOnExit {
    if (_isReadingAloud) return true;
    if (_hasEndlessMemory) return true;

    final Object task = _attempt.currentTask.task;

    return task is RealTimeTask && task.isRealTime;
  }

  void _pauseForExitDialog() {
    _stopHelpAudio();
    if (!_pausesOnExit) return;
    if (!mounted || !_pauseOnExitDialog || _isExitPaused) return;

    _resumeStopwatchAfterExit = _stopwatch.isRunning;
    _stopwatch.stop();

    setState(() => _isExitPaused = true);
  }

  void _resumeAfterExitDialog() {
    // Достатньо _isExitPaused: пауза ставилася лише там, де треба.
    if (!mounted || !_isExitPaused) return;

    if (_resumeStopwatchAfterExit) _stopwatch.start();

    setState(() => _isExitPaused = false);
  }

  void _finishOnQuit() {
    if (!mounted || _isFinishing) return;

    _markFinishing();

    unawaited(_finishAttempt(completionReason: TopicCompletionReason.quit));
  }

  /// Секундомір стоїть, поки грає довідка (якщо тема цього вимагає).
  void _onHelpAudioPlaying(bool playing) {
    if (!mounted || !_topic.pauseTimerOnHelpAudio) return;

    if (playing) {
      if (_helpAudioActive || _isFinishing) return;

      _helpAudioActive = true;
      _resumeStopwatchAfterHelp = _stopwatch.isRunning;
      _stopwatch.stop();
      return;
    }

    _releaseHelpPause();
  }

  /// Знімає паузу секундоміра, яку поставила довідка.
  void _releaseHelpPause() {
    if (!_helpAudioActive) return;

    _helpAudioActive = false;

    if (_resumeStopwatchAfterHelp && !_isFinishing && !_isExitPaused) {
      _stopwatch.start();
    }

    _resumeStopwatchAfterHelp = false;
  }

  /// Зупиняє довідку (відповідь, вихід, завершення).
  void _stopHelpAudio() {
    _releaseHelpPause();
    _helpAudio.stop();
  }

  /// Ta-da: зарахована оцінка або новий рекорд серії.
  /// Незарахована спроба (🤷) звучить тихо.
  bool _isSuccessfulResult(TopicResult result) {
    if (result.kind == TopicResultKind.streak) {
      final best = result.bestAttempt;

      return best != null &&
          best.completedAt == result.currentAttempt.completedAt &&
          result.currentStreak > 0;
    }

    return result.currentIsPassed;
  }

  Future<void> _restoreStreak() async {
    final preferences = await ref.read(appPreferencesProvider.future);
    if (!mounted) return;

    final goal = _endlessMemory?.targetStreak;
    final saved = preferences.getSavedStreak(_topic.id);
    final usable =
        saved != null &&
            saved.isUsable(
              goal: goal,
              countdown: _topic.automaticTermination?.countdown,
            )
        ? saved
        : null;

    setState(() {
      _preferences = preferences;
      _streakReady = true;

      if (usable == null) return;

      _restoredStreak = usable.streak;
      _storedStreak = usable.streak;
      _elapsedOffset = usable.elapsed;
      _streak = StreakProgress(current: usable.streak, best: usable.streak);
      if (goal != null) _completedProgressSteps += usable.streak;
    });
  }

  void _saveStreak(int? streak) {
    if (_isFinishing) return;

    final goal = _endlessMemory?.targetStreak;
    final goalReached = goal != null && _streak.best >= goal;

    _storedStreak = streak == null || streak == 0 || goalReached
        ? null
        : streak;
    _writeStreak();
  }

  void _writeStreak() {
    final preferences = _preferences;
    if (preferences == null) return;

    final streak = _storedStreak;

    unawaited(
      streak == null
          ? preferences.clearSavedStreak(_topic.id)
          : preferences.setSavedStreak(
              _topic.id,
              SavedStreak(streak: streak, elapsed: _elapsed),
            ),
    );
  }

  String _exitNote() {
    final l10n = context.l10n;
    final savesResult = _hasSavableProgress();

    if (_storedStreak != null) {
      return savesResult ? l10n.exitSavedStreakContinues : l10n.exitStreakSaved;
    }

    if (!savesResult) return l10n.resultWillBeLost;

    return _streak.current > 0 ? l10n.exitSavedWithoutStreak : l10n.exitSaved;
  }

  bool _losesOnExit() {
    if (_storedStreak != null) return false;
    if (!_hasSavableProgress()) return true;

    // Відкрита картка: результат збережеться, а поточна серія ні.
    return _streak.current > 0;
  }
}
