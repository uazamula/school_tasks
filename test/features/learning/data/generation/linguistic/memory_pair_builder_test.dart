import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/word_parts.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/matching_pair.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/matching_pair_picker.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

void main() {
  test('літери без апострофа', () {
    expect(
      wordParts(
        word: "м'яч",
        syllables: const ["м'яч"],
        kind: WordPartKind.letter,
        language: Language.uk,
      ),
      ['м', 'я', 'ч'],
    );
  });

  test('порожні склади відкидаються', () {
    expect(
      wordParts(
        word: 'рука',
        syllables: const ['ру', ' ', 'ка'],
        kind: WordPartKind.syllable,
        language: Language.uk,
      ),
      ['ру', 'ка'],
    );
  });

  MatchingPair pair(String key, Set<String> fits) => MatchingPair(
    left: TextContent(fits.join()),
    right: TextContent(key),
    partKey: key,
    fittingKeys: fits,
  );

  final pool = [
    pair('т', {'к', 'і', 'т'}),
    pair('к', {'р', 'а', 'к'}),
    pair('с', {'с', 'и', 'р'}),
  ];

  test('неоднозначні пари не потрапляють разом', () {
    for (var seed = 0; seed < 20; seed++) {
      final keys = pickUnambiguousPairs(
        pool,
        2,
        Random(seed),
      )!.map((p) => p.partKey).toSet();

      expect(keys.containsAll({'т', 'к'}), isFalse);
    }
  });

  test('null, якщо набір неможливий', () {
    expect(pickUnambiguousPairs(pool, 3, Random(1)), isNull);
  });
}
