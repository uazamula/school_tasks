import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/slot_assembly_letters.dart';
import 'package:school_tasks/features/learning/domain/word_content/alphabets.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

void main() {
  group('SlotAssemblyLetters.split', () {
    test('слово ділиться на літери в нижньому регістрі', () {
      expect(SlotAssemblyLetters.split('Риба', Language.uk), [
        'р', 'и', 'б', 'а', //
      ]);
    });

    test('апостроф і дефіс стають слотами', () {
      expect(SlotAssemblyLetters.split("м'ята", Language.uk), [
        'м', "'", 'я', 'т', 'а', //
      ]);
      expect(SlotAssemblyLetters.split('жар-птиця', Language.uk), [
        'ж', 'а', 'р', '-', 'п', 'т', 'и', 'ц', 'я', //
      ]);
    });

    test('турецька абетка', () {
      expect(SlotAssemblyLetters.split('KUŞ', Language.tr), ['k', 'u', 'ş']); //
    });

    test('пробіл, цифра, чужа літера, порожнє — null', () {
      expect(SlotAssemblyLetters.split('Дім Тут', Language.uk), isNull);
      expect(SlotAssemblyLetters.split('кіт2', Language.uk), isNull);
      expect(SlotAssemblyLetters.split('cat', Language.uk), isNull);
      expect(SlotAssemblyLetters.split('', Language.uk), isNull);
    });

    test('лише знаки без літер — null', () {
      expect(SlotAssemblyLetters.split("-'", Language.uk), isNull);
    });
  });

  group('SlotAssemblyLetters дистрактори', () {
    test('кандидати не містять літер слова', () {
      final candidates = SlotAssemblyLetters.distractorCandidates([
        'м', 'а', //
      ], Language.uk);

      expect(candidates, isNot(contains('м')));
      expect(candidates, isNot(contains('а')));
      expect(candidates, hasLength(Alphabets.uk.length - 2));
    });

    test('рівно count унікальних літер без літер слова', () {
      final picked = SlotAssemblyLetters.pickDistractors(
        wordLetters: ['м', 'а', 'м', 'а'], //
        language: Language.uk,
        count: 5,
        random: Random(1),
      );

      expect(picked, hasLength(5));
      expect(picked.toSet(), hasLength(5));
      expect(picked.toSet().intersection({'м', 'а'}), isEmpty);
    });

    test('кандидатів менше за count — усі наявні', () {
      final picked = SlotAssemblyLetters.pickDistractors(
        wordLetters: Alphabets.en.take(24).toList(),
        language: Language.en,
        count: 10,
        random: Random(1),
      );

      expect(picked.toSet(), {'y', 'z'});
    });

    test('count 0 — порожньо', () {
      expect(
        SlotAssemblyLetters.pickDistractors(
          wordLetters: ['а'],
          language: Language.uk,
          count: 0,
          random: Random(1),
        ),
        isEmpty,
      );
    });
  });
}
