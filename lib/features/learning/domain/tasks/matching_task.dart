import '../results/task_result.dart';
import '../task_data/matching_button_config.dart';
import 'content/matching_answer.dart';
import 'content/matching_pair.dart';
import 'interactions/matching_interaction.dart';
import 'learning_task.dart';
import 'progress_reporting_task.dart';
import 'solutions/matching_evaluator.dart';
import 'solutions/solution.dart';
import 'task_answer_state.dart';

class MatchingTask extends LearningTask<MatchingAnswer, List<MatchingPair>>
    with ProgressReportingTask {
  MatchingTask({required super.prompt, required this.pairs, this.buttonConfig})
    : super(
        interaction: const MatchingInteraction(),
        solution: Solution<MatchingAnswer, List<MatchingPair>>(
          value: pairs,
          evaluator: const MatchingEvaluator(),
        ),
      );

  @override
  int get progressSteps => pairs.length;
  final MatchingButtonConfig? buttonConfig;

  /// Пари, відібрані для конкретного завдання.
  final List<MatchingPair> pairs;

  @override
  TaskResult<MatchingAnswer, List<MatchingPair>> checkAnswer(
    MatchingAnswer answer,
  ) {
    final isCorrect = solution.evaluate(answer);

    return TaskResult<MatchingAnswer, List<MatchingPair>>(
      state: isCorrect ? TaskAnswerState.correct : TaskAnswerState.incorrect,
      selectedAnswer: answer,
      solution: solution,
    );
  }
}
