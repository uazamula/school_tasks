/// Геометрія блока бульбашок, що падає як ціле.
///
/// Чиста логіка без Flutter: розбиття на ряди, висота сітки,
/// швидкість падіння й положення блока в момент торкання низу.
/// Низ рахується за останнім рядом, де ще є видимі елементи.
class FallingBlockLayout {
  FallingBlockLayout({
    required List<int> optionIndices,
    required this.elementSize,
    required this.spacing,
    this.maxColumns = 4,
  }) : rows = splitIntoRows(optionIndices, maxColumns);

  final double elementSize;
  final double spacing;
  final int maxColumns;

  /// Індекси варіантів по рядах (зверху вниз).
  final List<List<int>> rows;

  int get rowCount => rows.length;

  /// Висота всієї сітки.
  double get gridHeight => _heightOfRows(rowCount);

  double _heightOfRows(int count) =>
      count == 0 ? 0 : count * elementSize + (count - 1) * spacing;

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
  /// висоту області за [fallDuration]. 0 — блок не падає (немає місця
  /// або нульова тривалість).
  double velocity({
    required double areaHeight,
    required Duration fallDuration,
  }) {
    final travel = areaHeight - gridHeight;
    final micros = fallDuration.inMicroseconds;

    if (travel <= 0 || micros <= 0) return 0;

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
