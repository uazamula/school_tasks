import 'dart:math';

import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/word_content/alphabets.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

/// Розбиття слова на літерні слоти й добір літер-дистракторів.
/// Чиста логіка без Flutter.
abstract final class SlotAssemblyLetters {
  static final RegExp _joiner = RegExp(r"^[\-'’ʼ]$");

  /// Слоти слова в нижньому регістрі за графемами. Апостроф і дефіс
  /// теж слоти. null, якщо слово порожнє, не має жодної літери абетки
  /// або містить інші символи (пробіли, цифри, літери чужої абетки).
  static List<String>? split(String word, Language language) {
    final lower = MatchingTextCase.lowercase.format(word.trim(), language);
    final chars = lower.characters.toList();

    if (chars.isEmpty) return null;

    final alphabet = Alphabets.of(language).toSet();
    var hasLetter = false;

    for (final char in chars) {
      if (alphabet.contains(char)) {
        hasLetter = true;
      } else if (!_joiner.hasMatch(char)) {
        return null;
      }
    }

    return hasLetter ? chars : null;
  }

  /// Літери абетки, яких немає в слові.
  static List<String> distractorCandidates(
    List<String> wordLetters,
    Language language,
  ) {
    final used = wordLetters.toSet();

    return [
      for (final letter in Alphabets.of(language))
        if (!used.contains(letter)) letter,
    ];
  }

  /// До [count] унікальних літер-дистракторів у випадковому порядку.
  /// Якщо кандидатів менше, повертає всіх.
  static List<String> pickDistractors({
    required List<String> wordLetters,
    required Language language,
    required int count,
    required Random random,
  }) {
    final candidates = distractorCandidates(wordLetters, language)
      ..shuffle(random);

    return candidates.take(count).toList();
  }
}
