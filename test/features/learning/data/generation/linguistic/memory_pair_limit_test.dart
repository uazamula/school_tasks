import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/memory_pair_builder.dart';

void main() {
  const items = [1, 2, 3, 4, 5];

  test('null повертає всі елементи в тому ж порядку', () {
    expect(limitRandom(items, null, Random(1)), items);
  });

  test('ліміт, не менший за кількість, повертає всі', () {
    expect(limitRandom(items, 5, Random(1)), items);
    expect(limitRandom(items, 10, Random(1)), items);
  });

  test('менший ліміт дає унікальну підмножину', () {
    final result = limitRandom(items, 3, Random(1));

    expect(result, hasLength(3));
    expect(result.toSet(), hasLength(3));
    expect(items, containsAll(result));
  });

  test('вхідний список не змінюється', () {
    final source = [...items];
    limitRandom(source, 3, Random(1));

    expect(source, items);
  });
}
