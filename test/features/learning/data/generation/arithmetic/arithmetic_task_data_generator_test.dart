import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/arithmetic/arithmetic_operation.dart';
import 'package:school_tasks/features/learning/data/generation/arithmetic/arithmetic_task_data_generator.dart';

void main() {
  test('вираз для додавання та множення', () {
    String build(int a, ArithmeticOperation op, int b) =>
        ArithmeticTaskDataGenerator.expression(a, op, b);

    expect(build(3, ArithmeticOperation.addition, 11), '3 + 11 =');
    expect(build(5, ArithmeticOperation.multiplication, 7), '5 × 7 =');
  });
}
