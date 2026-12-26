import 'package:flutter/foundation.dart';

import '../../../domain/evaluation/accuracy_result.dart';
import '../../../domain/evaluation/streak_progress.dart';
import '../../../domain/results/task_result.dart';

/// Колбеки, якими віджети завдань повідомляють сторінку про події.
class TaskCallbacks {
  const TaskCallbacks({
    required this.onTaskAnswered,
    required this.onProgressStep,
    required this.onCorrectPair,
    required this.onIncorrectPair,
    required this.onIncorrectPairAttempt,
    required this.onAccuracyChanged,
    this.onCorrectSlotFilled,
    this.onElementReachedEdge,
    this.onStreakChanged,
    this.onReadAloudChanged,
    this.onStreakCheckpoint,
  });

  /// Лише для endless Memory. Викликати ДО onIncorrectPairAttempt.
  final ValueChanged<StreakProgress>? onStreakChanged;

  /// Завдання повністю виконане.
  final ValueChanged<TaskResult<dynamic, dynamic>> onTaskAnswered;

  /// Один крок прогресу (правильно складена пара).
  final VoidCallback onProgressStep;

  /// Правильна спроба: пара або слот (звук вдачі).
  final VoidCallback onCorrectPair;

  /// Неправильна спроба: пара або слот (звук невдачі).
  final VoidCallback onIncorrectPair;

  /// Реєструє неправильну спробу; true — ліміт помилок вичерпано.
  final bool Function() onIncorrectPairAttempt;

  /// Змінилася точність Matching/SlotAssembly.
  final ValueChanged<AccuracyResult> onAccuracyChanged;

  /// Правильно заповнено слот; аргумент — кількість заповнених слотів.
  final ValueChanged<int>? onCorrectSlotFilled;

  /// Падаючий елемент досяг краю.
  final VoidCallback? onElementReachedEdge;

  /// Почалося (true) або закінчилося (false) озвучення складеного слова.
  final ValueChanged<bool>? onReadAloudChanged;

  /// Серія, яку можна зберегти; null — картка відкрита, зберігати нічого.
  final ValueChanged<int?>? onStreakCheckpoint;
}
