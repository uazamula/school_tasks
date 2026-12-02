import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/word_content/alphabets.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

/// Зіставлення натиснутої клавіші з літерою завдання.
///
/// Порівнює за згенерованим символом без урахування регістру.
/// Регістр нормалізується з урахуванням мови (турецькі I/ı, İ/i).
class KeyMatcher {
  KeyMatcher(this.language) : _alphabet = Alphabets.of(language).toSet();

  final Language language;
  final Set<String> _alphabet;

  /// Приводить символ до нижнього регістру за правилами мови.
  String normalize(String char) {
    return MatchingTextCase.lowercase.format(char, language);
  }

  /// true, якщо символ є літерою абетки мови завдання.
  bool isLetter(String char) => _alphabet.contains(normalize(char));

  /// true, якщо натиснутий символ відповідає цільовій літері.
  bool matches(String pressed, String target) {
    return normalize(pressed) == normalize(target);
  }
}
