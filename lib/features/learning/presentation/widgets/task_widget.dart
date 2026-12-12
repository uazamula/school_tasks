import 'package:flutter/material.dart';

import 'package:school_tasks/features/learning/domain/grid_position.dart';
import 'package:school_tasks/features/learning/domain/rational.dart';
import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/matching_answer.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/matching_pair.dart';
import 'package:school_tasks/features/learning/domain/tasks/falling_letters_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/fraction_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/input_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/matching_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/memory_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/position_selection_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/selection_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/slot_assembly_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/word_input_task.dart';
import 'package:school_tasks/features/learning/presentation/widgets/falling_letters_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/fraction_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/input_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/matching_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/memory/memory_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/position_selection_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/selection_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly_task_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/task_callbacks.dart';
import 'package:school_tasks/features/learning/presentation/widgets/task_interaction_layout.dart';
import 'package:school_tasks/features/learning/presentation/widgets/task_prompt_widget.dart';
import 'package:school_tasks/features/learning/presentation/widgets/word_input_task_widget.dart';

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

  /// Кількість елементів, які треба скласти.
  /// null — невідома (тоді ефект без явних steps має 1 крок).
  int? get _targetTotal {
    final t = task;
    if (t is SlotAssemblyTask) return t.correctAnswers.length;
    return null;
  }

  Widget buildPrompt() {
    return TaskPromptWidget(
      key: ObjectKey(_key),
      prompt: task.prompt,
      scrollable: promptScrollable,
      targetProgress: targetProgress,
      targetTotal: _targetTotal,
      feedbackDuration: feedbackDuration,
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
