import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

/// Перевірки символів слова для фільтра. Чиста логіка.
///
/// Регістр не важливий (з урахуванням мови: турецькі I/ı, İ/i), різні
/// апострофи (', ’, ʼ, ‘) вважаються одним символом. Пробіли ігноруються.
abstract final class WordChars {
  static const Set<String> _apostrophes = {'’', 'ʼ', '‘'};

  /// Символ у нижньому регістрі за правилами мови, апострофи зведено до '.
  static String normalize(String char, Language language) {
    final lower = MatchingTextCase.lowercase.format(char, language);
    return _apostrophes.contains(lower) ? "'" : lower;
  }

  static Set<String> _normalizeAll(Iterable<String> chars, Language language) {
    return {
      for (final item in chars)
        for (final char in item.characters) normalize(char, language),
    };
  }

  static Iterable<String> _wordChars(String word, Language language) sync* {
    for (final char in word.characters) {
      if (char.trim().isEmpty) continue;
      yield normalize(char, language);
    }
  }

  /// Чи містить слово хоча б один із [chars].
  static bool containsAny(String word, Set<String> chars, Language language) {
    final set = _normalizeAll(chars, language);
    if (set.isEmpty) return false;

    return _wordChars(word, language).any(set.contains);
  }

  /// Чи складається слово лише із символів [chars].
  /// Дефіс і апостроф теж мають бути в наборі.
  static bool onlyFrom(String word, Set<String> chars, Language language) {
    final set = _normalizeAll(chars, language);

    return _wordChars(word, language).every(set.contains);
  }
}
