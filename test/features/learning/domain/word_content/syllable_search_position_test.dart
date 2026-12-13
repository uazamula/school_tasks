import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';

void main() {
  group('SyllableSearchPosition.middle', () {
    const middle = SyllableSearchPosition.middle;

    test('порожній список дає порожній результат', () {
      expect(middle.select(const []), isEmpty);
    });

    test('одна чи дві частини не мають середини', () {
      expect(middle.select(const ['а']), isEmpty);
      expect(middle.select(const ['а', 'б']), isEmpty);
    });

    test('три частини дають одну середню', () {
      expect(middle.select(const ['а', 'б', 'в']), ['б']);
    });

    test('довге слово дає всі частини без країв', () {
      expect(middle.select(const ['а', 'н', 'а', 'н', 'а', 'с']), [
        'н', 'а', 'н', 'а', //
      ]);
    });

    test('ананас: літера «а» є серед середніх', () {
      final parts = const ['а', 'н', 'а', 'н', 'а', 'с'];

      expect(middle.select(parts), contains('а'));
    });

    test('апельсин: «а» лише на краю, середніх «а» немає', () {
      final parts = const ['а', 'п', 'е', 'л', 'ь', 'с', 'и', 'н'];

      expect(middle.select(parts), isNot(contains('а')));
    });
  });
}
