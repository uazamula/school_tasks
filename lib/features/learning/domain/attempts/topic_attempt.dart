import 'dart:collection';

import 'package:school_tasks/features/learning/domain/attempts/attempt_task.dart';
import 'package:school_tasks/features/learning/domain/attempts/topic_attempt_result.dart';
import 'package:school_tasks/features/learning/domain/evaluation/accuracy_result.dart';
import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_progress.dart';

import 'mistake_retry_config.dart';

class TopicAttempt {
  TopicAttempt({
    required List<AttemptTask<dynamic, dynamic>> tasks,
    this.mistakeRetry,
  }) : _tasks = List.of(tasks),
       firstPassCount = tasks.length;

  /// Черга завдань: перший прохід, далі повтори, що додаються в кінець.
  final List<AttemptTask<dynamic, dynamic>> _tasks;

  /// Кількість завдань першого проходу. Лише вони впливають на
  /// точність і прогрес.
  final int firstPassCount;

  final MistakeRetryConfig? mistakeRetry;

  List<AttemptTask<dynamic, dynamic>> get tasks => UnmodifiableListView(_tasks);

  List<AttemptTask<dynamic, dynamic>> get firstPassTasks =>
      UnmodifiableListView(_tasks.sublist(0, firstPassCount));

  int currentTaskIndex = 0;

  AttemptTask<dynamic, dynamic> get currentTask => _tasks[currentTaskIndex];

  /// Чи триває зараз повторення помилок.
  bool get isRetryPhase => currentTask.isRetry;

  bool get isFinished => _tasks.every((task) => task.isAnswered);

  /// Кількість відповідей першого проходу.
  int get completedTasks =>
      firstPassTasks.where((task) => task.isAnswered).length;

  final Map<int, AccuracyResult> _taskAccuracy = {};

  int get incorrectAnswers {
    var incorrect = 0;

    for (final task in firstPassTasks) {
      final result = task.result;

      if (result == null) {
        continue;
      }

      if (result.accuracy != null) {
        incorrect += result.accuracy!.total - result.accuracy!.correct;
      } else if (!result.isCorrect) {
        incorrect++;
      }
    }

    return incorrect;
  }

  void recordResult(TaskResult<dynamic, dynamic> result) {
    final current = currentTask;
    current.result = result;

    _scheduleRetryIfNeeded(current, result);
  }

  /// Додає в кінець черги повтор завдання, якщо в ньому були помилки.
  void _scheduleRetryIfNeeded(
    AttemptTask<dynamic, dynamic> attemptTask,
    TaskResult<dynamic, dynamic> result,
  ) {
    final config = mistakeRetry;

    if (config == null || !_hasMistakes(result)) {
      return;
    }

    final maxRounds = config.maxRounds;

    if (maxRounds != null && attemptTask.retryCount >= maxRounds) {
      return;
    }

    _tasks.add(
      AttemptTask<dynamic, dynamic>(
        task: attemptTask.task,
        retryCount: attemptTask.retryCount + 1,
      ),
    );
  }

  bool _hasMistakes(TaskResult<dynamic, dynamic> result) {
    final accuracy = result.accuracy;

    if (accuracy != null) {
      return accuracy.correct < accuracy.total;
    }

    return !result.isCorrect;
  }

  bool moveToNextTask() {
    if (currentTaskIndex >= _tasks.length - 1) {
      return false;
    }

    currentTaskIndex++;
    return true;
  }

  /// Результат першого проходу. Повтори в нього не входять.
  TopicAttemptResult getResult({required Duration duration}) {
    var correct = 0;
    var total = 0;

    for (var index = 0; index < firstPassCount; index++) {
      final taskAttempt = _tasks[index];
      final result = taskAttempt.result;

      if (result != null) {
        if (result.accuracy != null) {
          correct += result.accuracy!.correct;
          total += result.accuracy!.total;
        } else {
          total += 1;

          if (result.isCorrect) {
            correct += 1;
          }
        }
      } else {
        final accuracy = _taskAccuracy[index];
        if (accuracy != null) {
          correct += accuracy.correct;
          total += accuracy.total;
        } else {
          total += progressStepsOf(taskAttempt.task);
        }
      }
    }

    return TopicAttemptResult(
      totalTasks: firstPassCount,
      completedTasks: completedTasks,
      accuracy: AccuracyResult(correct: correct, total: total),
      duration: duration,
    );
  }

  void updateTaskAccuracy(int taskIndex, AccuracyResult accuracy) {
    // Точність повторів не фіксуємо.
    if (taskIndex >= firstPassCount) {
      return;
    }

    _taskAccuracy[taskIndex] = accuracy;
  }
}
