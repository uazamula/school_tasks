import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/memory_board_picker.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/memory_pair.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';

void main() {
  MemoryPair pair(String id, String key, Set<String> fits) => MemoryPair(
    id: id,
    hiddenContent: TextContent(id),
    faceFront: TextContent(key),
    partKey: key,
    fittingKeys: fits,
  );

  final cat = pair('кіт', 'т', {'к', 'і', 'т'});
  final crab = pair('рак', 'к', {'р', 'а', 'к'});
  final cheese = pair('сир', 'с', {'с', 'и', 'р'});

  test('неоднозначні пари конфліктують в обидва боки', () {
    expect(MemoryBoardPicker.conflicts(cat, crab), isTrue);
    expect(MemoryBoardPicker.conflicts(crab, cat), isTrue);
    expect(MemoryBoardPicker.conflicts(cat, cheese), isFalse);
  });

  test('withId зберігає частини слова', () {
    final copy = cat.withId('x');

    expect(copy.partKey, 'т');
    expect(copy.fittingKeys, cat.fittingKeys);
  });
}
