import '../results/task_result.dart';
import 'content/task_prompt.dart';
import 'interactions/task_interaction.dart';
import 'solutions/solution.dart';

abstract class LearningTask<TAnswer, TSolution> {
  const LearningTask({
    required this.prompt,
    required this.interaction,
    required this.solution,
  });

  final TaskPrompt prompt;
  final TaskInteraction interaction;
  final Solution<TAnswer, TSolution> solution;

  TaskResult<TAnswer, TSolution> checkAnswer(TAnswer answer);
}
