import '../math/rational.dart';
import '../results/task_result.dart';
import 'input_mode.dart';
import 'interactions/input_interaction.dart';
import 'learning_task.dart';
import 'task_answer_state.dart';

class InputTask extends LearningTask<Rational, Rational> {
  InputTask({
    required super.prompt,
    required super.solution,
    required InputMode inputMode,
  }) : super(interaction: InputInteraction(inputMode: inputMode));

  InputMode get inputMode => (interaction as InputInteraction).inputMode;

  @override
  TaskResult<Rational, Rational> checkAnswer(Rational userAnswer) {
    final isCorrect = solution.evaluate(userAnswer);

    return TaskResult<Rational, Rational>(
      state: isCorrect ? TaskAnswerState.correct : TaskAnswerState.incorrect,
      selectedAnswer: userAnswer,
      solution: solution,
    );
  }
}
