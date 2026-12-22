import 'package:flutter/material.dart';

import '../results/task_result.dart';
import '../task_data/fraction_task_data.dart';
import 'interactions/fraction_interaction.dart';
import 'learning_task.dart';
import 'solutions/fraction_evaluator.dart';
import 'solutions/solution.dart';
import 'task_answer_state.dart';

class FractionTask extends LearningTask<Set<int>, int> {
  FractionTask({
    required super.prompt,
    required this.numerator,
    required this.denominator,
    required this.parts,
    this.selectionMode = FractionSelectionMode.both,
    this.decoration = FractionDecoration.plain,
    this.baseColor,
    this.selectedColor,
  }) : super(
         interaction: const FractionInteraction(),
         solution: Solution<Set<int>, int>(
           value: parts * numerator ~/ denominator,
           evaluator: const FractionEvaluator(),
         ),
       );

  final int numerator;
  final int denominator;
  final int parts;
  final FractionSelectionMode selectionMode;
  final FractionDecoration decoration;
  final Color? baseColor;

  /// Колір таці, що видно на місці забраного шматка. null — колір теми.
  final Color? selectedColor;

  int get requiredSelectedParts => parts * numerator ~/ denominator;

  @override
  TaskResult<Set<int>, int> checkAnswer(Set<int> answer) {
    final isCorrect = solution.evaluate(answer);

    return TaskResult<Set<int>, int>(
      state: isCorrect ? TaskAnswerState.correct : TaskAnswerState.incorrect,
      selectedAnswer: answer,
      solution: solution,
    );
  }
}
