import 'dart:math';

import '../tasks/learning_task_type.dart';

/// Визначає, скільки завдань кожного типу потрапить у спробу.
abstract final class TaskTypePlan {
  static Map<LearningTaskType, int> resolve({
    required Map<LearningTaskType, int>? requested,
    required Map<LearningTaskType, int> available,
    void Function(String message)? onWarning,
  }) {
    final result = <LearningTaskType, int>{};

    for (final entry in (requested ?? available).entries) {
      final type = entry.key;
      final wanted = entry.value;

      if (wanted < 0) {
        throw ArgumentError.value(wanted, type.name, 'Must not be negative.');
      }

      final have = available[type] ?? 0;

      if (wanted > have) {
        onWarning?.call('${type.name}: запрошено $wanted, доступно $have.');
      }

      final count = min(wanted, have);
      if (count > 0) result[type] = count;
    }

    return result;
  }
}
