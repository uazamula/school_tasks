import 'package:flutter/material.dart';

import '../../../domain/math/grid_position.dart';
import '../../../domain/math/rational.dart';
import '../../../domain/results/task_result.dart';
import '../../../domain/tasks/content/matching_answer.dart';
import '../../../domain/tasks/content/matching_pair.dart';
import '../../../domain/tasks/falling_letters_task.dart';
import '../../../domain/tasks/fraction_task.dart';
import '../../../domain/tasks/input_task.dart';
import '../../../domain/tasks/learning_task.dart';
import '../../../domain/tasks/matching_task.dart';
import '../../../domain/tasks/memory_task.dart';
import '../../../domain/tasks/position_selection_task.dart';
import '../../../domain/tasks/selection_task.dart';
import '../../../domain/tasks/slot_assembly_task.dart';
import '../../../domain/tasks/word_input_task.dart';
import '../falling_letters/falling_letters_task_widget.dart';
import '../fraction/fraction_task_widget.dart';
import '../input/input_task_widget.dart';
import '../input/word_input_task_widget.dart';
import '../matching/matching_task_widget.dart';
import '../memory/memory_task_widget.dart';
import '../position_selection/position_selection_task_widget.dart';
import '../selection/selection_task_widget.dart';
import '../slot_assembly/slot_assembly_task_widget.dart';
import '../task_prompt/task_prompt_widget.dart';
import 'task_callbacks.dart';
import 'task_interaction_layout.dart';

class TaskWidget extends StatelessWidget {
  const TaskWidget({
    super.key,
    required this.task,
    required this.result,
    required this.promptScrollable,
    required this.callbacks,
    required this.feedbackEnabled,
    this.interactionScrollable = false,
    this.targetProgress = 0,
    this.feedbackDuration,
    this.paused = false,
    this.instanceKey,
    this.initialStreak = 0,
  });

  /// Ідентифікує конкретну появу завдання на екрані. Повтор використовує
  /// те саме завдання, тому ключ береться з AttemptTask.
  final Object? instanceKey;

  Object get _key => instanceKey ?? task;
  final Duration? feedbackDuration;

  final LearningTask<dynamic, dynamic> task;
  final TaskResult<dynamic, dynamic>? result;
  final bool promptScrollable;
  final bool interactionScrollable;
  final TaskCallbacks callbacks;
  final bool feedbackEnabled;
  final int targetProgress;
  final bool paused;

  /// Відновлена серія для endless Memory.
  final int initialStreak;

  /// Кількість елементів, які треба скласти.
  /// null — невідома (тоді ефект без явних steps має 1 крок).
  int? get _targetTotal {
    final t = task;
    if (t is SlotAssemblyTask) return t.correctAnswers.length;
    if (t is WordInputTask) return t.answerLetters.length;
    return null;
  }

  /// WordInput розкриває ціль повністю після відповіді з фідбеком.
  int get _shownProgress {
    final t = task;
    final answered = result?.isAnswered ?? false;

    if (t is WordInputTask && feedbackEnabled && answered) {
      return t.answerLetters.length;
    }

    return targetProgress;
  }

  Widget buildPrompt() {
    return TaskPromptWidget(
      key: ObjectKey(_key),
      prompt: task.prompt,
      scrollable: promptScrollable,
      targetTotal: _targetTotal,
      feedbackDuration: feedbackDuration,
      targetProgress: _shownProgress,
    );
  }

  Widget buildInteraction() {
    // Matching сам керує розкладкою, тому без обгортки.
    if (task is MatchingTask) {
      return _buildMatching();
    }

    final interaction = _buildScalableInteraction();

    if (interaction == null) {
      return const SizedBox.shrink();
    }

    return TaskInteractionScalingBoundary(child: interaction);
  }

  /// Віджет взаємодії для типів, що вкладаються в TaskInteractionScalingBoundary.
  Widget? _buildScalableInteraction() {
    if (task is SelectionTask) {
      return SelectionTaskWidget<dynamic, dynamic, dynamic>(
        key: ObjectKey(_key),
        task: task as SelectionTask<dynamic, dynamic, dynamic>,
        result: result,
        interactionScrollable: interactionScrollable,
        onTaskAnswered: callbacks.onTaskAnswered,
        feedbackEnabled: feedbackEnabled,
      );
    }

    if (task is FractionTask) {
      return FractionTaskWidget(
        key: ObjectKey(_key),
        task: task as FractionTask,
        result: result as TaskResult<Set<int>, int>?,
        interactionScrollable: interactionScrollable,
        onTaskAnswered: callbacks.onTaskAnswered,
        feedbackEnabled: feedbackEnabled,
      );
    }

    if (task is PositionSelectionTask) {
      return PositionSelectionTaskWidget(
        key: ObjectKey(_key),
        task: task as PositionSelectionTask,
        result: result as TaskResult<List<GridPosition>, List<GridPosition>>?,
        interactionScrollable: interactionScrollable,
        onTaskAnswered: callbacks.onTaskAnswered,
        feedbackEnabled: feedbackEnabled,
      );
    }

    if (task is WordInputTask) {
      return WordInputTaskWidget(
        key: ObjectKey(_key),
        task: task as WordInputTask,
        result: result as TaskResult<String, String>?,
        interactionScrollable: interactionScrollable,
        onTaskAnswered: callbacks.onTaskAnswered,
        feedbackEnabled: feedbackEnabled,
        paused: paused,
        onReadAloudChanged: callbacks.onReadAloudChanged,
      );
    }

    if (task is InputTask) {
      return InputTaskWidget(
        key: ObjectKey(_key),
        task: task as InputTask,
        result: result as TaskResult<Rational, Rational>?,
        interactionScrollable: interactionScrollable,
        onTaskAnswered: callbacks.onTaskAnswered,
        feedbackEnabled: feedbackEnabled,
      );
    }

    if (task is SlotAssemblyTask) {
      return _buildSlotAssembly();
    }

    if (task is MemoryTask) {
      return _buildMemory();
    }

    if (task is FallingLettersTask) {
      // Сцена сама керує розміром, тому маркер без FittedBox.
      return TaskInteractionScalingBoundary(child: _buildFallingLetters());
    }

    return null;
  }

  Widget _buildMatching() {
    return MatchingTaskWidget(
      key: ObjectKey(_key),
      task: task as MatchingTask,
      result: result as TaskResult<MatchingAnswer, List<MatchingPair>>?,
      onTaskAnswered: callbacks.onTaskAnswered,
      onProgressStep: callbacks.onProgressStep,
      onCorrectPair: callbacks.onCorrectPair,
      onIncorrectPair: callbacks.onIncorrectPair,
      feedbackEnabled: feedbackEnabled,
      onIncorrectPairAttempt: callbacks.onIncorrectPairAttempt,
      onAccuracyChanged: callbacks.onAccuracyChanged,
    );
  }

  Widget _buildSlotAssembly() {
    return SlotAssemblyTaskWidget<dynamic>(
      key: ObjectKey(_key),
      task: task as SlotAssemblyTask<dynamic>,
      result: result as TaskResult<List<dynamic>, List<dynamic>>?,
      interactionScrollable: interactionScrollable,
      onTaskAnswered: callbacks.onTaskAnswered,
      onAccuracyChanged: callbacks.onAccuracyChanged,
      // Звук фідбеку після кожної спроби доставки елемента в слот,
      // за тим самим принципом, що й у Matching.
      onCorrectSlotFilled: (progress) {
        if (feedbackEnabled) callbacks.onCorrectPair();
        callbacks.onCorrectSlotFilled?.call(progress);
      },
      onIncorrectAttempt: () {
        final shouldFinish = callbacks.onIncorrectPairAttempt();
        if (feedbackEnabled) callbacks.onIncorrectPair();
        return shouldFinish;
      },
      onElementReachedEdge: callbacks.onElementReachedEdge,
      paused: paused,
      onReadAloudChanged: callbacks.onReadAloudChanged,
    );
  }

  Widget _buildMemory() {
    return MemoryTaskWidget(
      key: ObjectKey(_key),
      task: task as MemoryTask,
      onTaskAnswered: callbacks.onTaskAnswered,
      onProgressStep: callbacks.onProgressStep,
      onCorrectPair: callbacks.onCorrectPair,
      onIncorrectPair: callbacks.onIncorrectPair,
      onIncorrectPairAttempt: callbacks.onIncorrectPairAttempt,
      onAccuracyChanged: callbacks.onAccuracyChanged,
      onStreakChanged: callbacks.onStreakChanged,
      feedbackEnabled: feedbackEnabled,
      paused: paused,
      initialStreak: initialStreak,
      onStreakCheckpoint: callbacks.onStreakCheckpoint,
    );
  }

  Widget _buildFallingLetters() {
    return FallingLettersTaskWidget(
      key: ObjectKey(_key),
      task: task as FallingLettersTask,
      onTaskAnswered: callbacks.onTaskAnswered,
      onProgressStep: callbacks.onProgressStep,
      onCorrectPair: callbacks.onCorrectPair,
      onIncorrectPair: callbacks.onIncorrectPair,
      onIncorrectPairAttempt: callbacks.onIncorrectPairAttempt,
      onAccuracyChanged: callbacks.onAccuracyChanged,
      paused: paused,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [buildPrompt(), buildInteraction()],
    );
  }
}
