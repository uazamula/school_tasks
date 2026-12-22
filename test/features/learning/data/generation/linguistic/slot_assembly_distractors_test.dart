import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/slot_assembly_distractors.dart';

void main() {
  const pool = {'а': 'а', 'ма': 'ма', 'ра': 'ра', 'сто': 'сто'};

  List<String> keys(bool matchLength) => SlotAssemblyDistractors.candidates(
    correctKeys: {'ма'},
    pool: pool,
    matchLength: matchLength,
  ).map((e) => e.key).toList();

  test('з matchLength лишає лише ту саму довжину', () {
    expect(keys(true), ['ра']);
  });

  test('без matchLength прибирає тільки правильні', () {
    expect(keys(false), ['а', 'ра', 'сто']);
  });

  test('довжина береться зі складу, що відповідає масці', () {
    final result = SlotAssemblyDistractors.candidates(
      correctKeys: {'бу', 'ряк'},
      pool: {'ба': 'ба', 'бо': 'бо', 'бир': 'бир', 'блюд': 'блюд'},
      matchLength: true,
      pattern: 'б*',
    );

    expect(result.map((e) => e.key), ['ба', 'бо']);
  });
}
