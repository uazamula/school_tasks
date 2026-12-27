import '../../data/generation/linguistic/matching_text_case.dart';
import '../results/task_result.dart';
import '../task_data/slot_assembly_read_aloud.dart';
import '../task_data/word_input_task_data.dart';
import '../word_content/language.dart';
import 'content/audio_content.dart';
import 'interactions/word_input_interaction.dart';
import 'learning_task.dart';
import 'solutions/equals_evaluator.dart';
import 'solutions/solution.dart';
import 'task_answer_state.dart';

class WordInputTask extends LearningTask<String, String> {
  WordInputTask({
    required super.prompt,
    required List<String> answerLetters,
    required List<String> keys,
    required WordInputKeyMode keyMode,
    required this.displayCase,
    required this.language,
    this.letterAudio = const {},
    this.readAloud,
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

  /// Літера (нижній регістр) → озвучка.
  final Map<String, AudioContent> letterAudio;

  /// null: без озвучення після відповіді.
  final SlotAssemblyReadAloud? readAloud;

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
