import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/selection_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';

void main() {
  String keyOf(TaskContent content) => switch (content) {
    ImageContent(:final imagePath) => imagePath,
    EmojiContent(:final emoji) => emoji,
    _ => throw StateError('Unexpected content: $content'),
  };

  test('correct words repeat evenly for a single target', () {
    for (var seed = 0; seed < 50; seed++) {
      final tasks = SelectionTaskDataGenerator(
        bank: ukWordBank,
        taskCount: 5,
        promptElement: SelectionElement.letter,
        optionElement: SelectionElement.image,
        targetParts: {'Е'},
        position: SyllableSearchPosition.first,
        allowSameWordDistractors: false,
        printDiagnostics: false,
        random: Random(seed),
      ).generate().cast<SelectionTaskData<TaskContent>>();

      final counts = <String, int>{};

      for (final task in tasks) {
        final key = keyOf(task.correctAnswers.single);
        counts[key] = (counts[key] ?? 0) + 1;
      }

      expect(counts.length, greaterThanOrEqualTo(4));
      expect(counts.values, everyElement(lessThanOrEqualTo(2)));
    }
  });
}
