import '../../../domain/word_content/alphabets.dart';
import '../../../domain/word_content/language.dart';

/// Вид частини слова.
enum WordPartKind { syllable, letter }

/// Частини слова в порядку запису; порожній список, якщо їх не виділити.
List<String> wordParts({
  required String word,
  required List<String> syllables,
  required WordPartKind kind,
  required Language language,
}) {
  return switch (kind) {
    WordPartKind.syllable => [
      for (final s in syllables)
        if (s.trim().isNotEmpty) s.trim(),
    ],
    WordPartKind.letter => Alphabets.lettersOf(word, language) ?? const [],
  };
}
