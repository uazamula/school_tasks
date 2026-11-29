import 'package:school_tasks/features/learning/domain/task_data/selection_button_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_count_range.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';

class SelectionTaskData<TOption> extends TaskData {
  const SelectionTaskData({
    required super.prompt,
    required this.correctAnswers,
    required this.wrongAnswers,
    this.correctAnswerCount = 1,
    this.wrongAnswerCount = 0,   // було required
    this.countRange,
    this.requiresConfirmation = false,
    this.buttonConfig,
  });

  /// Якщо задано, кількість правильних обирається з діапазону на кожну
  /// спробу, а [correctAnswerCount] і [wrongAnswerCount] ігноруються.
  final SelectionCountRange? countRange;

  bool get isMultiple {
    final range = countRange;
    return range == null ? correctAnswerCount > 1 : !range.isSingle;
  }

  final List<TOption> correctAnswers;
  final List<TOption> wrongAnswers;

  final int correctAnswerCount;
  final int wrongAnswerCount;

  final bool requiresConfirmation;

  final SelectionButtonConfig? buttonConfig;
}
