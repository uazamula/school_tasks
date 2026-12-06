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

  group('FallingBlockLayout геометрія (кола)', () {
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

  group('FallingBlockLayout явні ряди', () {
    // Ряди [0], [1], [2,3]; висота 60, крок 8.
    const layout = FallingBlockLayout(
      rows: [
        [0],
        [1],
        [2, 3],
      ],
      elementHeight: 60,
      rowSpacing: 8,
    );

    test('висота сітки', () {
      expect(layout.gridHeight, 196);
    });

    test('схований цілий розтягнутий ряд піднімає видимий низ', () {
      expect(layout.visibleBottom({}), 196);
      expect(layout.visibleBottom({2}), 196);
      expect(layout.visibleBottom({2, 3}), 128);
      expect(layout.visibleBottom({1, 2, 3}), 60);
    });

    test('canFall = false → швидкість 0', () {
      const stuck = FallingBlockLayout(
        rows: [
          [0],
        ],
        elementHeight: 60,
        rowSpacing: 8,
        canFall: false,
      );

      expect(
        stuck.velocity(
          areaHeight: 360,
          fallDuration: const Duration(seconds: 2),
        ),
        0,
      );
    });
  });

  group('FallingBlockLayout.fit', () {
    FallingBlockLayout fit(List<double> widths, {double areaHeight = 360}) =>
        FallingBlockLayout.fit(
          optionIndices: List.generate(widths.length, (i) => i),
          baseWidths: widths,
          baseHeight: 60,
          spacing: 8,
          baseRowSpacing: 8,
          areaWidth: 280,
          areaHeight: areaHeight,
          maxWidth: 270,
        );

    test('порожній список', () {
      final layout = fit([]);

      expect(layout.rows, isEmpty);
      expect(layout.scale, 1);
      expect(layout.canFall, isTrue);
    });

    test('кола збігаються зі старою розкладкою без стискання', () {
      for (var n = 0; n <= 16; n++) {
        final layout = fit(List.filled(n, 60.0));

        expect(
          layout.rows,
          FallingBlockLayout.splitIntoRows(List.generate(n, (i) => i), 4),
          reason: 'n=$n',
        );
        expect(layout.scale, 1, reason: 'n=$n');
        expect(layout.rowSpacing, 8, reason: 'n=$n');
        expect(layout.canFall, isTrue, reason: 'n=$n');
      }
    });

    test('довгі бульбашки: спершу стискається крок, потім масштаб', () {
      // 5 рядів по 270: на повному розмірі 300 + 4·2 + 90 = 398 > 360.
      final layout = fit(List.filled(5, 270.0));

      expect(layout.rows, hasLength(5));
      expect(layout.scale, closeTo(352 / 390, 1e-9));
      expect(layout.rowSpacing, closeTo(2, 1e-6));
      expect(layout.canFall, isTrue);

      // Сітка плюс запас 1,5 висоти заповнюють область.
      expect(
        layout.gridHeight + 1.5 * layout.elementHeight,
        closeTo(360, 1e-6),
      );
    });

    test('3 ряди по 270 вміщуються лише стисканням кроку', () {
      // 180 + 2·8 + 90 = 286 ≤ 360: без стискання.
      final roomy = fit(List.filled(3, 270.0));
      expect(roomy.scale, 1);
      expect(roomy.rowSpacing, 8);

      // 4 ряди: 240 + 3·8 + 90 = 354 ≤ 360: теж без стискання.
      final four = fit(List.filled(4, 270.0));
      expect(four.scale, 1);
      expect(four.rowSpacing, 8);
    });

    test('мала область: стискаються й кола', () {
      // 2 ряди кіл у висоті 160: 218 > 160.
      final layout = fit(List.filled(8, 60.0), areaHeight: 160);

      expect(layout.rows, hasLength(2));
      expect(layout.scale, closeTo(158 / 210, 1e-9));
      expect(layout.rowSpacing, closeTo(2, 1e-6));
      expect(layout.canFall, isTrue);
    });

    test('екстремальний випадок: масштаб не нижче 0,6 і падіння немає', () {
      final layout = fit(List.filled(20, 270.0));

      expect(layout.scale, 0.6);
      expect(layout.canFall, isFalse);
      expect(
        layout.velocity(
          areaHeight: 360,
          fallDuration: const Duration(seconds: 2),
        ),
        0,
      );
    });
  });
}
