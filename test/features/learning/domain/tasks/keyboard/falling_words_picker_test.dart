import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/falling_words_picker.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

void main() {
  List<String> pick({
    required List<String> words,
    int count = 3,
    int maxRepeats = 1,
    int? minLength,
    int? maxLength,
    Language language = Language.en,
    int seed = 1,
  }) {
    return FallingWordsPicker.pick(
      words: words,
      language: language,
      count: count,
      maxRepeats: maxRepeats,
      minLength: minLength,
      maxLength: maxLength,
      random: Random(seed),
    );
  }

  group('FallingWordsPicker', () {
    test('count дорівнює кількості слів: усі різні', () {
      final result = pick(words: ['cat', 'dog', 'owl'], count: 3);

      expect(result.toSet(), {'cat', 'dog', 'owl'});
    });

    test('слово повторюється не більше maxRepeats разів', () {
      final result = pick(words: ['cat', 'dog'], count: 5, maxRepeats: 3);

      expect(result.length, 5);
      expect(result.where((w) => w == 'cat').length, lessThanOrEqualTo(3));
      expect(result.where((w) => w == 'dog').length, lessThanOrEqualTo(3));
    });

    test('повтори не йдуть поспіль', () {
      for (var seed = 0; seed < 50; seed++) {
        final result = pick(
          words: ['cat', 'dog'],
          count: 6,
          maxRepeats: 3,
          seed: seed,
        );

        for (var i = 1; i < result.length; i++) {
          expect(result[i], isNot(result[i - 1]));
        }
      }
    });

    test('фільтр довжини в символах', () {
      final result = pick(
        words: ['a', 'cat', 'horse', 'elephant'],
        count: 2,
        minLength: 3,
        maxLength: 5,
      );

      expect(result.toSet(), {'cat', 'horse'});
    });

    test('пробіли нормалізуються, дублікати зливаються', () {
      final result = pick(words: ['a  b', ' a b ', 'c-d'], count: 2);

      expect(result.toSet(), {'a b', 'c-d'});
    });

    test('цифри, кома, дефіс і пробіл дозволені', () {
      final result = pick(words: ['one, 2-3'], count: 1);

      expect(result, ['one, 2-3']);
    });

    test('непідтримуваний символ — помилка', () {
      expect(() => pick(words: ['hello!']), throwsStateError);
      expect(
        () => pick(words: ['привіт'], language: Language.en),
        throwsStateError,
      );
    });

    test('українські слова з українською абеткою', () {
      final result = pick(
        words: ['Київ', 'море'],
        count: 2,
        language: Language.uk,
      );

      expect(result.toSet(), {'Київ', 'море'});
    });

    test('замало слів — помилка', () {
      expect(() => pick(words: ['cat', 'dog'], count: 3), throwsStateError);
      expect(
        () => pick(words: ['cat'], count: 1, minLength: 5),
        throwsStateError,
      );
    });
  });
}
