import 'package:school_tasks/features/learning/domain/task_data/word_input_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/task_interaction.dart';

class WordInputInteraction extends TaskInteraction {
  WordInputInteraction({
    required List<String> keys,
    required this.keyMode,
    required this.length,
  }) : keys = List.unmodifiable(keys);

  /// Клавіші в порядку показу (нижній регістр).
  final List<String> keys;
  final WordInputKeyMode keyMode;

  /// Кількість слотів.
  final int length;
}
