import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task.dart';

class AttemptTask<TAnswer, TSolution> {
  AttemptTask({required this.task, this.retryCount = 0});

  final LearningTask<TAnswer, TSolution> task;

  /// 0 — перший прохід, 1 і більше — повтор після помилок.
  final int retryCount;

  TaskResult<TAnswer, TSolution>? result;

  bool get isAnswered => result != null;

  bool get isRetry => retryCount > 0;
}
