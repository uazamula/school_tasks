import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/attempts/task_type_plan.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';

void main() {
  const selection = LearningTaskType.selection;
  const input = LearningTaskType.input;

  test('без requested бере всі доступні', () {
    final result = TaskTypePlan.resolve(
      requested: null,
      available: {selection: 3, input: 0},
    );

    expect(result, {selection: 3});
  });

  test('не вказаний тип не береться', () {
    final result = TaskTypePlan.resolve(
      requested: {selection: 2},
      available: {selection: 3, input: 5},
    );

    expect(result, {selection: 2});
  });

  test('зменшує до доступного і попереджає', () {
    final warnings = <String>[];
    final result = TaskTypePlan.resolve(
      requested: {selection: 10, input: 1},
      available: {selection: 3},
      onWarning: warnings.add,
    );

    expect(result, {selection: 3});
    expect(warnings, hasLength(2));
  });
}
