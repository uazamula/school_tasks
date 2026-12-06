import 'dart:math';

import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/bubble_geometry.dart';

/// Геометрія блока бульбашок, що падає як ціле.
///
/// Чиста логіка без Flutter: ряди, висота сітки, швидкість падіння
/// і положення блока в момент торкання низу. Висота всіх рядів однакова
/// ([elementHeight]), тож ширини впливають лише на розбиття на ряди.
/// Низ рахується за останнім рядом, де ще є видимі елементи.
class FallingBlockLayout {
  const FallingBlockLayout({
    required this.rows,
    required this.elementHeight,
    required this.rowSpacing,
    this.scale = 1,
    this.canFall = true,
  });

  /// Усі елементи — кола однакового розміру, розбиття за кількістю в ряді.
  factory FallingBlockLayout.circles({
    required List<int> optionIndices,
    required double elementSize,
    required double spacing,
    int maxColumns = 4,
  }) => FallingBlockLayout(
    rows: splitIntoRows(optionIndices, maxColumns),
    elementHeight: elementSize,
    rowSpacing: spacing,
  );

  /// Розкладка з урахуванням ширин і розміру області.
  ///
  /// 1. Пакуємо за повними розмірами. Якщо блок із запасом на падіння
  ///    ([reserveFactor] висот) вміщується, крок рядів береться якомога
  ///    ближчий до [baseRowSpacing], але не менший за [minRowSpacing].
  /// 2. Інакше зменшуємо масштаб (не нижче [minScale]) так, щоб блок
  ///    вмістився при мінімальному кроці рядів, і перепаковуємо за
  ///    зменшеними ширинами (рядів не побільшає).
  /// 3. Якщо навіть так не вміщується, [canFall] = false.
  ///
  /// [baseWidths] індексуються за номером варіанта. Горизонтальний
  /// [spacing] не масштабується.
  factory FallingBlockLayout.fit({
    required List<int> optionIndices,
    required List<double> baseWidths,
    required double baseHeight,
    required double spacing,
    required double baseRowSpacing,
    required double areaWidth,
    required double areaHeight,
    required double maxWidth,
    double minRowSpacing = 2,
    double reserveFactor = 1.5,
    double minScale = 0.6,
    int maxColumns = 4,
  }) {
    assert(minRowSpacing <= baseRowSpacing);
    assert(minScale > 0 && minScale <= 1);

    List<List<int>> packAt(double scale) {
      final height = baseHeight * scale;

      final limit = min(
        areaWidth,
        BubbleRowPacker.rowLimit(
          maxWidth: maxWidth,
          height: height,
          spacing: spacing,
          maxColumns: maxColumns,
        ),
      );

      final positions = BubbleRowPacker.pack(
        widths: [for (final index in optionIndices) baseWidths[index] * scale],
        maxRowWidth: limit,
        spacing: spacing,
        maxColumns: maxColumns,
      );

      return [
        for (final row in positions) [for (final p in row) optionIndices[p]],
      ];
    }

    double rowSpacingFor(int rowCount, double height) {
      if (rowCount <= 1) return baseRowSpacing;

      final free = areaHeight - reserveFactor * height - rowCount * height;

      return max(minRowSpacing, min(baseRowSpacing, free / (rowCount - 1)));
    }

    bool fitsIn(int rowCount, double height, double rowSpacing) {
      final needed =
          rowCount * height +
          (rowCount - 1) * rowSpacing +
          reserveFactor * height;

      return needed <= areaHeight + _eps;
    }

    final rows = packAt(1);

    if (rows.isEmpty) {
      return FallingBlockLayout(
        rows: rows,
        elementHeight: baseHeight,
        rowSpacing: baseRowSpacing,
      );
    }

    final fullRowSpacing = rowSpacingFor(rows.length, baseHeight);

    if (fitsIn(rows.length, baseHeight, fullRowSpacing)) {
      return FallingBlockLayout(
        rows: rows,
        elementHeight: baseHeight,
        rowSpacing: fullRowSpacing,
      );
    }

    final n = rows.length;
    final ideal =
        (areaHeight - (n - 1) * minRowSpacing) /
        ((n + reserveFactor) * baseHeight);
    final scale = max(minScale, min(1.0, ideal));

    final scaledRows = packAt(scale);
    final height = baseHeight * scale;
    final rowSpacing = rowSpacingFor(scaledRows.length, height);

    return FallingBlockLayout(
      rows: scaledRows,
      elementHeight: height,
      rowSpacing: rowSpacing,
      scale: scale,
      canFall: fitsIn(scaledRows.length, height, rowSpacing),
    );
  }

  static const double _eps = 1e-6;

  /// Індекси варіантів по рядах (зверху вниз).
  final List<List<int>> rows;

  /// Висота бульбашки з урахуванням [scale].
  final double elementHeight;

  /// Вертикальна відстань між рядами.
  final double rowSpacing;

  /// Множник розміру бульбашок (1 — без стискання).
  final double scale;

  /// false — блок не вміщується навіть після стискання й не падає.
  final bool canFall;

  int get rowCount => rows.length;

  /// Висота всієї сітки.
  double get gridHeight => _heightOfRows(rowCount);

  double _heightOfRows(int count) =>
      count == 0 ? 0 : count * elementHeight + (count - 1) * rowSpacing;

  /// Відстань від верху блока до низу останнього ряду з видимими
  /// елементами. 0 — видимих елементів немає.
  double visibleBottom(Set<int> hiddenIndices) {
    for (var row = rows.length - 1; row >= 0; row--) {
      if (rows[row].any((index) => !hiddenIndices.contains(index))) {
        return _heightOfRows(row + 1);
      }
    }

    return 0;
  }

  /// Положення верху блока, коли видимий низ торкається краю області.
  double edgeTop({
    required double areaHeight,
    required Set<int> hiddenIndices,
  }) => areaHeight - visibleBottom(hiddenIndices);

  /// Швидкість у пікселях за секунду: повний блок пролітає вільну
  /// висоту області за [fallDuration]. 0 — блок не падає (не вміщується,
  /// немає місця або нульова тривалість).
  double velocity({
    required double areaHeight,
    required Duration fallDuration,
  }) {
    final travel = areaHeight - gridHeight;
    final micros = fallDuration.inMicroseconds;

    if (!canFall || travel <= 0 || micros <= 0) return 0;

    return travel / (micros / 1e6);
  }

  /// Ділить елементи на ряди не довші за [maxColumns], якомога рівніше;
  /// довші ряди зверху. Порядок елементів зберігається.
  static List<List<int>> splitIntoRows(List<int> items, int maxColumns) {
    assert(maxColumns >= 1);

    final itemCount = items.length;
    if (itemCount == 0) return const [];

    final rowCount = (itemCount + maxColumns - 1) ~/ maxColumns;
    final baseCount = itemCount ~/ rowCount;
    final extraCount = itemCount % rowCount;

    var offset = 0;

    return List.generate(rowCount, (rowIndex) {
      final count = baseCount + (rowIndex < extraCount ? 1 : 0);
      final row = items.sublist(offset, offset + count);
      offset += count;
      return row;
    });
  }
}
