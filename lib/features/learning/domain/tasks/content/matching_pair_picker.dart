import 'dart:math';

import 'matching_pair.dart';

/// Випадкові [count] пар, серед яких кожна частина слова підходить лише
/// до своєї пари. null — такий набір знайти не вдалося.
List<MatchingPair>? pickUnambiguousPairs(
  List<MatchingPair> pool,
  int count,
  Random random, {
  int tries = 50,
}) {
  bool conflict(MatchingPair a, MatchingPair b) =>
      a.fittingKeys.contains(b.partKey) || b.fittingKeys.contains(a.partKey);

  for (var i = 0; i < tries; i++) {
    final result = <MatchingPair>[];

    for (final pair in [...pool]..shuffle(random)) {
      if (result.any((chosen) => conflict(chosen, pair))) continue;

      result.add(pair);
      if (result.length == count) return result;
    }
  }

  return null;
}
