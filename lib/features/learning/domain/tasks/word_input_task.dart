import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/task_data/word_input_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_result.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/word_input_interaction.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task.dart';
import 'package:school_tasks/features/learning/domain/tasks/solutions/equals_evaluator.dart';
import 'package:school_tasks/features/learning/domain/tasks/solutions/solution.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_answer_state.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

class WordInputTask extends LearningTask<String, String> {
  WordInputTask({
    required super.prompt,
    required List<String> answerLetters,
    required List<String> keys,
    required WordInputKeyMode keyMode,
    required this.displayCase,
    required this.language,
  }) : answerLetters = List.unmodifiable(answerLetters),
       super(
         interaction: WordInputInteraction(
           keys: keys,
           keyMode: keyMode,
           length: answerLetters.length,
         ),
         solution: Solution<String, String>(
           value: answerLetters.join(),
           evaluator: const EqualsEvaluator<String>(),
         ),
       );

  final List<String> answerLetters;
  final MatchingTextCase displayCase;
  final Language language;

  WordInputInteraction get wordInteraction =>
      interaction as WordInputInteraction;

  /// Літера для показу (з урахуванням регістру й мови).
  String display(String letter) => displayCase.format(letter, language);

  @override
  TaskResult<String, String> checkAnswer(String answer) {
    final isCorrect = solution.evaluate(answer);

    return TaskResult<String, String>(
      state: isCorrect ? TaskAnswerState.correct : TaskAnswerState.incorrect,
      selectedAnswer: answer,
      solution: solution,
    );
  }
}
