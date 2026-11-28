import 'package:school_tasks/features/learning/domain/grid_position.dart';
import 'package:school_tasks/features/learning/domain/task_data/position_selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/content_grid.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/selection_interaction.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/selection_mode.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/solutions/any_equals_evaluator.dart';
import 'package:school_tasks/features/learning/domain/tasks/solutions/set_equals_evaluator.dart';
import 'package:school_tasks/features/learning/domain/tasks/solutions/solution.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_answer_state.dart';

class PositionSelectionTask
    extends LearningTask<List<GridPosition>, List<GridPosition>> {
  PositionSelectionTask({
    required super.prompt,
    required this.grid,
    required List<GridPosition> correctPositions,
    required this.mode,
    this.requiresConfirmation = false,
    this.dragMode = PositionDragMode.none,
    this.contentScale = 0.55,
    this.maxHeightFraction = 0.45,
  }) : _correctPositions = correctPositions,
       super(
         interaction: SelectionInteraction(
           isMultiple: mode == SelectionMode.multiple,
           requiresConfirmation:
               mode == SelectionMode.multiple || requiresConfirmation,
         ),
         solution: Solution<List<GridPosition>, List<GridPosition>>(
           value: correctPositions,
           evaluator: mode == SelectionMode.single
               ? const AnyEqualsEvaluator<GridPosition>()
               : const SetEqualsEvaluator<GridPosition>(),
         ),
       );

  final ContentGrid grid;
  final List<GridPosition> _correctPositions;

  final SelectionMode mode;
  final bool requiresConfirmation;
  final PositionDragMode dragMode;
  final double contentScale;
  final double maxHeightFraction;

  List<GridPosition> get correctPositions =>
      List.unmodifiable(_correctPositions);

  @override
  TaskResult<List<GridPosition>, List<GridPosition>> checkAnswer(
    List<GridPosition> answer,
  ) {
    final isCorrect = solution.evaluate(answer);

    return TaskResult<List<GridPosition>, List<GridPosition>>(
      state: isCorrect ? TaskAnswerState.correct : TaskAnswerState.incorrect,
      selectedAnswer: answer,
      solution: solution,
    );
  }
}
