import 'dart:math';

/// Ширини бульбашок за виміряною шириною тексту. Чиста логіка.
abstract final class BubbleWidths {
  /// Відступ тексту з кожного боку як частка висоти бульбашки.
  static const double paddingFactor = 0.1;

  /// Ширини бульбашок: не менші за висоту (тобто коло), не більші
  /// за [maxWidth]. Для [uniform] усі дорівнюють найширшій.
  static List<double> compute({
    required List<double> textWidths,
    required double height,
    required double maxWidth,
    required bool uniform,
  }) {
    // Бульбашка не вужча за коло, навіть якщо maxWidth менший за висоту.
    final cap = max(height, maxWidth);

    final widths = [
      for (final text in textWidths)
        min(max(height, text + 2 * height * paddingFactor), cap),
    ];

    if (!uniform || widths.isEmpty) return widths;

    final widest = widths.reduce(max);
    return List.filled(widths.length, widest);
  }
}

/// Розбиття бульбашок на ряди за їхньою шириною. Чиста логіка.
abstract final class BubbleRowPacker {
  static const double _eps = 1e-6;

  /// Ліміт ширини ряду: не менший за [maxWidth] і не менший за ширину
  /// [maxColumns] кіл, щоб розкладка з колами лишалася як раніше.
  static double rowLimit({
    required double maxWidth,
    required double height,
    required double spacing,
    int maxColumns = 4,
  }) => max(maxWidth, maxColumns * height + (maxColumns - 1) * spacing);

  /// Повертає ряди як позиції в [widths] (зверху вниз, порядок збережено).
  ///
  /// 1. Жадібно рахується найменша кількість рядів за лімітом ширини
  ///    й кількості в ряді.
  /// 2. Елементи розподіляються рівно на цю кількість рядів так, щоб
  ///    сума квадратів ширин рядів була найменшою (без «3 + 1»).
  ///    За рівної вартості довші ряди лишаються вгорі.
  ///
  /// Елемент ширший за [maxRowWidth] займає ряд сам.
  static List<List<int>> pack({
    required List<double> widths,
    required double maxRowWidth,
    required double spacing,
    int maxColumns = 4,
  }) {
    assert(maxColumns >= 1);

    final n = widths.length;
    if (n == 0) return const [];

    final prefix = List<double>.filled(n + 1, 0);
    for (var i = 0; i < n; i++) {
      prefix[i + 1] = prefix[i] + widths[i];
    }

    double rowWidth(int from, int to) =>
        prefix[to] - prefix[from] + spacing * (to - from - 1);

    // Ряд [from, to) допустимий: не більше maxColumns і не ширший за ліміт.
    // Один елемент дозволено завжди.
    bool fits(int from, int to) =>
        to - from == 1 ||
        (to - from <= maxColumns && rowWidth(from, to) <= maxRowWidth + _eps);

    // 1. Найменша кількість рядів.
    var rowCount = 0;
    var start = 0;

    while (start < n) {
      var end = start + 1;

      while (end < n && fits(start, end + 1)) {
        end++;
      }

      rowCount++;
      start = end;
    }

    // 2. Найкраще розбиття рівно на rowCount рядів.
    // best[r][i] — найменша вартість розбиття елементів i..n-1 на r рядів.
    final best = List.generate(
      rowCount + 1,
      (_) => List<double>.filled(n + 1, double.infinity),
    );
    best[0][n] = 0;

    for (var r = 1; r <= rowCount; r++) {
      for (var i = 0; i < n; i++) {
        for (var j = i + 1; j <= n && fits(i, j); j++) {
          final tail = best[r - 1][j];
          if (tail == double.infinity) continue;

          final width = rowWidth(i, j);
          best[r][i] = min(best[r][i], width * width + tail);
        }
      }
    }

    final rows = <List<int>>[];
    start = 0;

    for (var r = rowCount; r >= 1; r--) {
      var maxEnd = start + 1;

      while (maxEnd < n && fits(start, maxEnd + 1)) {
        maxEnd++;
      }

      var bestEnd = start + 1;
      var bestCost = double.infinity;

      // Від більшого ряду до меншого: за рівної вартості перемагає довший.
      for (var j = maxEnd; j > start; j--) {
        final width = rowWidth(start, j);
        final cost = width * width + best[r - 1][j];

        if (cost < bestCost - _eps) {
          bestCost = cost;
          bestEnd = j;
        }
      }

      rows.add([for (var k = start; k < bestEnd; k++) k]);
      start = bestEnd;
    }

    return rows;
  }
}
