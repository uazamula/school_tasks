import 'package:flutter/material.dart';

import '../../data/generation/linguistic/matching_text_case.dart';
import '../results/task_result.dart';
import '../task_data/falling_letters_config.dart';
import '../word_content/language.dart';
import 'interactions/task_interaction.dart';
import 'keyboard/key_matcher.dart';
import 'learning_task.dart';
import 'progress_reporting_task.dart';
import 'real_time_task.dart';
import 'solutions/solution.dart';
import 'solutions/solution_evaluator.dart';
import 'task_answer_state.dart';

/// Завдання «натискай літери, що падають».
///
/// Відповідь — для кожної літери, чи її зараховано (true) чи пропущено.
/// Завершене завдання завжди має стан correct: кожна помилка вже
/// зареєстрована як спроба, а точність передається окремо (popped / total).
class FallingLettersTask extends LearningTask<List<bool>, List<String>>
    with ProgressReportingTask, RealTimeTask {
  FallingLettersTask({
    required super.prompt,
    required List<String> letters,
    required this.language,
    this.displayCase = MatchingTextCase.uppercase,
    this.config = const FallingLettersConfig(),
    this.caseSensitive = false,
    this.wrongCaseBehavior = WrongCaseBehavior.mistake,
  }) : super(
         interaction: FallingLettersInteraction(
           language: language,
           config: config,
         ),
         solution: Solution<List<bool>, List<String>>(
           value: List.unmodifiable(letters),
           evaluator: const FallingLettersSolutionEvaluator(),
         ),
       ) {
    if (letters.isEmpty) {
      throw ArgumentError('letters must not be empty.');
    }
  }

  final Language language;
  final MatchingTextCase displayCase;
  final FallingLettersConfig config;

  /// Літери в порядку появи (нижній регістр).
  List<String> get letters => solution.value;

  /// Регістр має значення: «Q» і «q» — різні цілі. Літери показуються
  /// як задано, displayCase ігнорується.
  final bool caseSensitive;

  /// Що робити, коли регістр не той (лише з caseSensitive).
  final WrongCaseBehavior wrongCaseBehavior;

  @override
  int get progressSteps =>
      letters.fold<int>(0, (sum, item) => sum + item.characters.length);

  @override
  TaskResult<List<bool>, List<String>> checkAnswer(List<bool> answer) {
    return TaskResult<List<bool>, List<String>>(
      state: solution.evaluate(answer)
          ? TaskAnswerState.correct
          : TaskAnswerState.incorrect,
      selectedAnswer: answer,
      solution: solution,
    );
  }
}

class FallingLettersInteraction extends TaskInteraction {
  const FallingLettersInteraction({
    required this.language,
    required this.config,
  });

  final Language language;
  final FallingLettersConfig config;
}

/// Відповідь повна, коли розв'язано кожну літеру.
class FallingLettersSolutionEvaluator
    extends SolutionEvaluator<List<bool>, List<String>> {
  const FallingLettersSolutionEvaluator();

  @override
  bool evaluate(List<bool> answer, List<String> solution) {
    return answer.length == solution.length;
  }
}
