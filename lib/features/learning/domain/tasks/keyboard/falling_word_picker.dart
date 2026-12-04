import 'dart:math';

import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/word_content/alphabets.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

/// Вибір слів і фраз зі списку для гри з падаючими словами.
abstract final class FallingWordsPicker {
  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _digit = RegExp(r'^[0-9]$');

  /// Прибирає зайві пробіли: по краях і подвійні всередині.
  static String normalize(String word) {
    return word.trim().replaceAll(_spaces, ' ');
  }

  /// Дозволені символи: літери абетки мови, цифри, пробіл, дефіс і кома.
  static bool isSupportedChar(String char, Language language) {
    final isLetter = char.toLowerCase() != char.toUpperCase();

    if (isLetter) {
      return Alphabets.of(
        language,
      ).contains(MatchingTextCase.lowercase.format(char, language));
    }

    return _digit.hasMatch(char) || char == ' ' || char == '-' || char == ',';
  }

  /// Бере [count] слів. Слово повторюється не більше [maxRepeats] разів,
  /// і лише після того, як використано всі інші слова поточного кола.
  ///
  /// Довжина — у символах (графемах), межі включно.
  static List<String> pick({
    required List<String> words,
    required Language language,
    required int count,
    required Random random,
    int maxRepeats = 1,
    int? minLength,
    int? maxLength,
  }) {
    if (count <= 0) {
      throw ArgumentError.value(count, 'count', 'must be positive');
    }
    if (maxRepeats <= 0) {
      throw ArgumentError.value(maxRepeats, 'maxRepeats', 'must be positive');
    }

    final pool = <String>{};

    for (final raw in words) {
      final word = normalize(raw);
      if (word.isEmpty) continue;

      // Помилка в даних краща за тихий пропуск слова.
      for (final char in word.characters) {
        if (!isSupportedChar(char, language)) {
          throw StateError(
            'Word "$word" has unsupported character "$char" for $language.',
          );
        }
      }

      final length = word.characters.length;
      if (minLength != null && length < minLength) continue;
      if (maxLength != null && length > maxLength) continue;

      pool.add(word);
    }

    final unique = pool.toList();

    if (unique.isEmpty || count > unique.length * maxRepeats) {
      throw StateError(
        'Need $count words, but have ${unique.length} unique words '
        'each allowed up to $maxRepeats times.',
      );
    }

    final picked = <String>[];

    while (picked.length < count) {
      final round = [...unique]..shuffle(random);

      // Те саме слово не йде двічі поспіль на межі кіл.
      if (picked.isNotEmpty && round.length > 1 && round.first == picked.last) {
        final last = round.length - 1;
        final first = round.first;
        round[0] = round[last];
        round[last] = first;
      }

      picked.addAll(round.take(count - picked.length));
    }

    return picked;
  }
}
