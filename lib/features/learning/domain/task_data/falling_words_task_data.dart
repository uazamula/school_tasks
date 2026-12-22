import '../../data/generation/linguistic/matching_text_case.dart';
import '../tasks/keyboard/key_matcher.dart';
import '../word_content/language.dart';
import 'falling_letters_config.dart';
import 'task_data.dart';

/// Дані завдання з падаючими словами й фразами.
///
/// З [words] береться [count] слів; кожне повторюється не більше
/// [maxRepeats] разів. Фільтр довжини рахується в символах.
class FallingWordsTaskData extends TaskData {
  const FallingWordsTaskData({
    required super.prompt,
    required this.words,
    required this.count,
    required this.language,
    this.maxRepeats = 1,
    this.minLength,
    this.maxLength,
    this.caseSensitive = false,
    this.wrongCaseBehavior = WrongCaseBehavior.mistake,
    this.displayCase = MatchingTextCase.unchanged,
    this.config = const FallingLettersConfig(
      secondsPerChar: 0.7,
      bubbleSize: 48,
      bubbleFontSizeFactor: 1.2,
    ),
  });

  /// Слова та словосполучення потрібної мови.
  final List<String> words;

  /// Скільки слів узяти в одну спробу (m).
  final int count;

  /// Скільки разів може повторитися одне слово (k).
  final int maxRepeats;

  final int? minLength;
  final int? maxLength;

  final Language language;

  /// Регістр має значення (див. FallingLettersTaskData).
  final bool caseSensitive;
  final WrongCaseBehavior wrongCaseBehavior;

  /// Регістр показу, коли caseSensitive вимкнено.
  final MatchingTextCase displayCase;

  /// Для слів обов'язковий config.secondsPerChar.
  final FallingLettersConfig config;
}
