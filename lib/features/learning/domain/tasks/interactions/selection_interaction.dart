import 'package:school_tasks/features/learning/domain/tasks/interactions/task_interaction.dart';

class SelectionInteraction extends TaskInteraction {
  const SelectionInteraction({
    required this.requiresConfirmation,
    required this.isMultiple,
    this.allowEmptyAnswer = false,
  });

  /// Порожній вибір можна підтвердити (правильна відповідь «жодного»).
  final bool allowEmptyAnswer;

  final bool requiresConfirmation;
  final bool isMultiple;

  bool get isSingle => !isMultiple;
}
