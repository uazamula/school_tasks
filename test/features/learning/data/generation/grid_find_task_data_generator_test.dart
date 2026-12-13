import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/grid_find_task_data_generator.dart';
import 'package:school_tasks/features/learning/domain/task_data/position_selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';

void main() {
  test('у клітинках цілі показується gridTarget, а не target', () {
    final generator = GridFindTaskDataGenerator(
      taskCount: 1,
      rows: 3,
      columns: 4,
      minTargets: 2,
      maxTargets: 4,
      target: const EmojiContent('🔊'),
      gridTarget: const TextContent('А'),
      distractors: GridFindTaskDataGenerator.letters(['Б', 'В', 'Г']),
      random: Random(1),
    );

    final data = generator.generate().single as PositionSelectionTaskData;

    for (final position in data.correctPositions) {
      final cell = data.grid.cells[position.row - 1][position.column - 1];
      expect(cell, const TextContent('А'));
    }
  });

  test('gridTarget серед дистракторів — помилка', () {
    expect(
      () => GridFindTaskDataGenerator(
        taskCount: 1,
        rows: 3,
        columns: 4,
        target: const EmojiContent('🔊'),
        gridTarget: const TextContent('А'),
        distractors: GridFindTaskDataGenerator.letters(['А', 'Б']),
      ),
      throwsArgumentError,
    );
  });
}
