import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/bubble_geometry.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/falling_block_layout.dart';

void main() {
  group('BubbleWidths.compute', () {
    test('короткий текст лишається колом', () {
      final widths = BubbleWidths.compute(
        textWidths: [20, 40],
        height: 60,
        maxWidth: 270,
        uniform: false,
      );

      expect(widths, [60, 60]);
    });

    test('довгий текст розтягує бульбашку на текст і відступи', () {
      final widths = BubbleWidths.compute(
        textWidths: [100],
        height: 60,
        maxWidth: 270,
        uniform: false,
      );

      expect(widths.single, closeTo(112, 1e-9));
    });

    test('ширина обмежена maxWidth', () {
      final widths = BubbleWidths.compute(
        textWidths: [400],
        height: 60,
        maxWidth: 270,
        uniform: false,
      );

      expect(widths, [270]);
    });

    test('maxWidth менший за висоту: не вужче за коло', () {
      final widths = BubbleWidths.compute(
        textWidths: [400],
        height: 60,
        maxWidth: 40,
        uniform: false,
      );

      expect(widths, [60]);
    });

    test('uniform: усі як найширша', () {
      final widths = BubbleWidths.compute(
        textWidths: [20, 100, 50],
        height: 60,
        maxWidth: 270,
        uniform: true,
      );

      expect(widths, everyElement(closeTo(112, 1e-9)));
      expect(widths, hasLength(3));
    });

    test('порожній список', () {
      expect(
        BubbleWidths.compute(
          textWidths: [],
          height: 60,
          maxWidth: 270,
          uniform: true,
        ),
        isEmpty,
      );
    });
  });

  group('BubbleRowPacker.rowLimit', () {
    test('не менше ширини чотирьох кіл', () {
      expect(
        BubbleRowPacker.rowLimit(maxWidth: 270, height: 60, spacing: 12),
        276,
      );
      expect(
        BubbleRowPacker.rowLimit(maxWidth: 400, height: 60, spacing: 12),
        400,
      );
    });
  });

  group('BubbleRowPacker.pack', () {
    test('порожній список — без рядів', () {
      expect(
        BubbleRowPacker.pack(widths: [], maxRowWidth: 276, spacing: 12),
        isEmpty,
      );
    });

    test('однакові кола збігаються зі старим розбиттям', () {
      for (final spacing in [8.0, 12.0]) {
        for (var n = 0; n <= 16; n++) {
          final rows = BubbleRowPacker.pack(
            widths: List.filled(n, 60.0),
            maxRowWidth: BubbleRowPacker.rowLimit(
              maxWidth: 270,
              height: 60,
              spacing: spacing,
            ),
            spacing: spacing,
          );

          expect(
            rows,
            FallingBlockLayout.splitIntoRows(List.generate(n, (i) => i), 4),
            reason: 'n=$n, spacing=$spacing',
          );
        }
      }
    });

    test('широкий елемент не вміщується з сусідом', () {
      expect(
        BubbleRowPacker.pack(
          widths: [60, 270, 60, 60],
          maxRowWidth: 276,
          spacing: 12,
        ),
        [
          [0],
          [1],
          [2, 3],
        ],
      );
    });

    test('елемент ширший за ліміт займає ряд сам', () {
      expect(
        BubbleRowPacker.pack(widths: [300, 60], maxRowWidth: 276, spacing: 12),
        [
          [0],
          [1],
        ],
      );
    });

    test('рівномірно розподіляє ряди замість «4 + 1»', () {
      // Жадібно виходить [4, 1], але [2, 3] збалансованіше.
      expect(
        BubbleRowPacker.pack(
          widths: [100, 100, 100, 60, 60],
          maxRowWidth: 400,
          spacing: 10,
        ),
        [
          [0, 1],
          [2, 3, 4],
        ],
      );
    });

    test('за рівної вартості довші ряди зверху', () {
      expect(
        BubbleRowPacker.pack(
          widths: [100, 100, 100, 100, 100],
          maxRowWidth: 276,
          spacing: 12,
        ),
        [
          [0, 1],
          [2, 3],
          [4],
        ],
      );
    });

    test('поважає maxColumns', () {
      expect(
        BubbleRowPacker.pack(
          widths: List.filled(5, 60.0),
          maxRowWidth: 1000,
          spacing: 12,
          maxColumns: 2,
        ),
        [
          [0, 1],
          [2, 3],
          [4],
        ],
      );
    });
  });
}
