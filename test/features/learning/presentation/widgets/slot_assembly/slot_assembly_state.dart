import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_assembly_state.dart';

void main() {
  test('findOptionForSlot: невикористаний правильний варіант', () {
    final state = SlotAssemblyState<String>(
      options: ['а', 'а', 'б'],
      correctAnswers: ['а', 'а'],
      requiresSequentialSelection: true,
    );

    expect(state.findOptionForSlot(0), 0);
    state.place(0, 0);
    expect(state.findOptionForSlot(0), isNull);
    expect(state.findOptionForSlot(1), 1);
    expect(state.findOptionForSlot(5), isNull);
  });
}
