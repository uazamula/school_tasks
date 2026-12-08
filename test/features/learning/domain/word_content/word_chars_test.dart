import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_chars.dart';

void main() {
  group('WordChars.containsAny', () {
    test('регістр не важливий', () {
      expect(WordChars.containsAny('Щука', {'щ'}, Language.uk), isTrue);
      expect(WordChars.containsAny('щука', {'Щ'}, Language.uk), isTrue);
      expect(WordChars.containsAny('риба', {'щ'}, Language.uk), isFalse);
    });

    test('апострофи вважаються однаковими', () {
      expect(WordChars.containsAny("м'ята", {'’'}, Language.uk), isTrue);
      expect(WordChars.containsAny('мʼята', {"'"}, Language.uk), isTrue);
      expect(WordChars.containsAny('мята', {"'"}, Language.uk), isFalse);
    });

    test('турецькі I/ı і İ/i', () {
      expect(WordChars.containsAny('ışık', {'I'}, Language.tr), isTrue);
      expect(WordChars.containsAny('ışık', {'İ'}, Language.tr), isFalse);
      expect(WordChars.containsAny('iş', {'İ'}, Language.tr), isTrue);
    });

    test('порожній набір нічого не відсіює', () {
      expect(WordChars.containsAny('риба', {}, Language.uk), isFalse);
    });

    test('пробіл ігнорується', () {
      expect(WordChars.containsAny('до дому', {' '}, Language.uk), isFalse);
    });
  });

  group('WordChars.onlyFrom', () {
    test('слово лише з дозволених символів', () {
      expect(WordChars.onlyFrom('мама', {'м', 'а'}, Language.uk), isTrue);
      expect(WordChars.onlyFrom('мати', {'м', 'а'}, Language.uk), isFalse);
    });

    test('регістр не важливий', () {
      expect(WordChars.onlyFrom('Мама', {'м', 'а'}, Language.uk), isTrue);
    });

    test('апостроф і дефіс мають бути дозволені явно', () {
      expect(WordChars.onlyFrom("м'я", {'м', 'я'}, Language.uk), isFalse);
      expect(WordChars.onlyFrom("м'я", {'м', 'я', '’'}, Language.uk), isTrue);
      expect(WordChars.onlyFrom('а-я', {'а', 'я', '-'}, Language.uk), isTrue);
    });

    test('пробіли ігноруються', () {
      expect(WordChars.onlyFrom('м а', {'м', 'а'}, Language.uk), isTrue);
    });
  });
}
