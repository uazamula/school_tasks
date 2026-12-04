import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/word_content/alphabets.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

/// Результат порівняння натиснутого символу з цільовим.
enum KeyMatch { match, wrongCase, mismatch }

/// Що робити, коли літера правильна, але регістр не той
/// (діє лише з caseSensitive).
enum WrongCaseBehavior {
  /// Це помилка (втрачається спроба).
  mistake,

  /// Лише підказка, без втрати спроби.
  hint,
}

final RegExp _digit = RegExp(r'^[0-9]$');

bool _isDigit(String char) => _digit.hasMatch(char);

/// true для символів, що мають регістр (літери будь-якої абетки).
bool _isLetterLike(String char) => char.toLowerCase() != char.toUpperCase();

/// Різні апострофи вважаються одним символом.
String _canon(String char) {
  const apostrophes = {'’', 'ʼ', '‘'};
  return apostrophes.contains(char) ? "'" : char;
}

/// Зіставлення натиснутої клавіші з літерою завдання.
///
/// Порівнює за згенерованим символом. Без [caseSensitive] регістр не
/// важливий (з урахуванням мови: турецькі I/ı, İ/i).
class KeyMatcher {
  KeyMatcher(
    this.language, {
    this.caseSensitive = false,
    this.wrongCase = WrongCaseBehavior.mistake,
    Iterable<String> targets = const [],
  }) : _alphabet = Alphabets.of(language).toSet(),
       _symbols = {
         for (final target in targets)
           for (final char in target.characters)
             if (!_isLetterLike(char) && !_isDigit(char)) _canon(char),
       };

  final Language language;
  final bool caseSensitive;
  final WrongCaseBehavior wrongCase;

  final Set<String> _alphabet;

  /// Символи завдання, що не є літерами й цифрами (розділові знаки тощо).
  final Set<String> _symbols;

  /// Приводить символ до нижнього регістру за правилами мови.
  String normalize(String char) {
    return MatchingTextCase.lowercase.format(char, language);
  }

  /// true, якщо натискання має значення: літера абетки (будь-який регістр),
  /// цифра або символ із цього завдання. Решта ігнорується.
  bool isKnown(String char) {
    if (_alphabet.contains(normalize(char))) return true;
    if (_isDigit(char)) return true;

    return _symbols.contains(_canon(char));
  }

  KeyMatch compare(String pressed, String target) {
    final p = _canon(pressed);
    final t = _canon(target);

    if (p == t) return KeyMatch.match;
    if (normalize(p) != normalize(t)) return KeyMatch.mismatch;

    return caseSensitive ? KeyMatch.wrongCase : KeyMatch.match;
  }
}
