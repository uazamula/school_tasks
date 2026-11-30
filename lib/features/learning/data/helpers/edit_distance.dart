import 'dart:math';

/// Редакційна відстань Левенштейна між двома рядками.
int editDistance(String a, String b) {
  final x = a.runes.toList();
  final y = b.runes.toList();

  var previous = List<int>.generate(y.length + 1, (i) => i);

  for (var i = 1; i <= x.length; i++) {
    final current = List<int>.filled(y.length + 1, 0);
    current[0] = i;

    for (var j = 1; j <= y.length; j++) {
      final cost = x[i - 1] == y[j - 1] ? 0 : 1;
      current[j] = min(
        min(current[j - 1] + 1, previous[j] + 1),
        previous[j - 1] + cost,
      );
    }

    previous = current;
  }

  return previous[y.length];
}
