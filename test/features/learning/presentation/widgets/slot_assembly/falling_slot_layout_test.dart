import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_block_layout.dart';

void main() {
  group('FallingBlockLayout.splitIntoRows', () {
    test('порожній список — без рядів', () {
      expect(FallingBlockLayout.splitIntoRows([], 4), isEmpty);
    });

    test('не більше maxColumns — один ряд', () {
      expect(FallingBlockLayout.splitIntoRows([0, 1, 2], 4), [
        [0, 1, 2],
      ]);
    });

    test('рівномірний розподіл, довші ряди зверху', () {
      expect(FallingBlockLayout.splitIntoRows([0, 1, 2, 3, 4], 4), [
        [0, 1, 2],
        [3, 4],
      ]);
      expect(FallingBlockLayout.splitIntoRows([0, 1, 2, 3, 4, 5, 6, 7, 8], 4), [
        [0, 1, 2],
        [3, 4, 5],
        [6, 7, 8],
      ]);
    });

    test('зберігає порядок індексів', () {
      expect(FallingBlockLayout.splitIntoRows([7, 3, 5, 1, 9], 4), [
        [7, 3, 5],
        [1, 9],
      ]);
    });
  });

  group('FallingBlockLayout геометрія', () {
    // 5 елементів → ряди [0,1,2] і [3,4]; висота 60 + 8 + 60 = 128.
    FallingBlockLayout layout() => FallingBlockLayout.circles(
      optionIndices: [0, 1, 2, 3, 4],
      elementSize: 60,
      spacing: 8,
    );

    test('висота сітки', () {
      expect(layout().gridHeight, 128);
      expect(
        FallingBlockLayout.circles(
          optionIndices: [],
          elementSize: 60,
          spacing: 8,
        ).gridHeight,
        0,
      );
    });

    test('видимий низ — за останнім рядом з видимими елементами', () {
      expect(layout().visibleBottom({}), 128);
      expect(layout().visibleBottom({0}), 128);
      expect(layout().visibleBottom({3}), 128);
      expect(layout().visibleBottom({3, 4}), 60);
      expect(layout().visibleBottom({0, 1, 2, 3, 4}), 0);
    });

    test('положення блока в момент торкання краю', () {
      expect(layout().edgeTop(areaHeight: 360, hiddenIndices: {}), 232);
      expect(layout().edgeTop(areaHeight: 360, hiddenIndices: {3, 4}), 300);
    });

    test('швидкість: вільна висота за тривалість падіння', () {
      expect(
        layout().velocity(
          areaHeight: 360,
          fallDuration: const Duration(seconds: 2),
        ),
        116,
      );
    });

    test('без вільного місця або тривалості блок не падає', () {
      expect(
        layout().velocity(
          areaHeight: 100,
          fallDuration: const Duration(seconds: 2),
        ),
        0,
      );
      expect(
        layout().velocity(areaHeight: 360, fallDuration: Duration.zero),
        0,
      );
    });
  });
}
