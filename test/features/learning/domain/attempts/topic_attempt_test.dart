import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/attempts/attempt_task.dart';
import 'package:school_tasks/features/learning/domain/attempts/mistake_retry_config.dart';
import 'package:school_tasks/features/learning/domain/attempts/topic_attempt.dart';
import 'package:school_tasks/features/learning/domain/evaluation/accuracy_result.dart';
import 'package:school_tasks/features/learning/domain/results/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_answer_state.dart';

/// Заглушка: логіці черги потрібні лише ідентичність і тип завдання.
class _FakeTask implements LearningTask<dynamic, dynamic> {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AttemptTask<dynamic, dynamic> _attemptTask() =>
    AttemptTask<dynamic, dynamic>(task: _FakeTask());

const _correct = TaskResult<dynamic, dynamic>(state: TaskAnswerState.correct);
const _incorrect = TaskResult<dynamic, dynamic>(
  state: TaskAnswerState.incorrect,
);

TaskResult<dynamic, dynamic> _withAccuracy(int correct, int total) =>
    TaskResult<dynamic, dynamic>(
      state: TaskAnswerState.correct,
      accuracy: AccuracyResult(correct: correct, total: total),
    );

TopicAttempt _attempt({int tasks = 1, MistakeRetryConfig? retry}) {
  return TopicAttempt(
    tasks: List.generate(tasks, (_) => _attemptTask()),
    mistakeRetry: retry,
  );
}

void main() {
  group('без повтору', () {
    test('помилка не додає завдань у чергу', () {
      final attempt = _attempt();

      attempt.recordResult(_incorrect);

      expect(attempt.tasks.length, 1);
      expect(attempt.isFinished, isTrue);
    });
  });

  group('з повтором', () {
    const retry = MistakeRetryConfig();

    test('помилка додає в кінець повтор того самого завдання', () {
      final attempt = _attempt(tasks: 2, retry: retry);
      final first = attempt.tasks.first.task;

      attempt.recordResult(_incorrect);

      expect(attempt.tasks.length, 3);
      expect(attempt.tasks.last.task, same(first));
      expect(attempt.tasks.last.retryCount, 1);
      expect(attempt.tasks.last.isAnswered, isFalse);
      expect(attempt.isFinished, isFalse);
    });

    test('правильна відповідь повтору не створює', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_correct);

      expect(attempt.tasks.length, 1);
      expect(attempt.isFinished, isTrue);
    });

    test('неповна точність вважається помилкою', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_withAccuracy(2, 3));

      expect(attempt.tasks.length, 2);
    });

    test('повна точність помилкою не є', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_withAccuracy(3, 3));

      expect(attempt.tasks.length, 1);
    });

    test('moveToNextTask переходить до повтору', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_incorrect);

      expect(attempt.moveToNextTask(), isTrue);
      expect(attempt.isRetryPhase, isTrue);
    });

    test('повтор з помилкою ставиться в кінець знову', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_incorrect);
      attempt.moveToNextTask();
      attempt.recordResult(_incorrect);

      expect(attempt.tasks.length, 3);
      expect(attempt.tasks.last.retryCount, 2);

      attempt.moveToNextTask();
      attempt.recordResult(_correct);

      expect(attempt.isFinished, isTrue);
    });

    test('maxRounds обмежує кількість повторів', () {
      final attempt = _attempt(retry: const MistakeRetryConfig(maxRounds: 1));

      attempt.recordResult(_incorrect);
      attempt.moveToNextTask();
      attempt.recordResult(_incorrect);

      expect(attempt.tasks.length, 2);
      expect(attempt.isFinished, isTrue);
    });
  });

  group('результат першого проходу', () {
    const retry = MistakeRetryConfig();

    test('повтори не впливають на точність і кількість завдань', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_incorrect);
      attempt.moveToNextTask();
      attempt.recordResult(_correct);

      final result = attempt.getResult(duration: Duration.zero);

      expect(result.totalTasks, 1);
      expect(result.completedTasks, 1);
      expect(result.accuracy.correct, 0);
      expect(result.accuracy.total, 1);
    });

    test('incorrectAnswers рахує лише перший прохід', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_incorrect);
      attempt.moveToNextTask();
      attempt.recordResult(_incorrect);

      expect(attempt.incorrectAnswers, 1);
    });

    test('updateTaskAccuracy ігнорує повтори', () {
      final attempt = _attempt(retry: retry);

      attempt.recordResult(_incorrect);
      attempt.moveToNextTask();
      attempt.updateTaskAccuracy(1, const AccuracyResult(correct: 5, total: 5));

      final result = attempt.getResult(duration: Duration.zero);

      expect(result.accuracy.total, 1);
    });

    test('firstPassTasks не містить повторів', () {
      final attempt = _attempt(tasks: 2, retry: retry);

      attempt.recordResult(_incorrect);

      expect(attempt.firstPassTasks.length, 2);
      expect(attempt.tasks.length, 3);
    });

    test('список tasks незмінний ззовні', () {
      final attempt = _attempt();

      expect(() => attempt.tasks.add(_attemptTask()), throwsUnsupportedError);
    });
  });
}
