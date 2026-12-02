import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/task_data/falling_letters_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

class FallingLettersTaskData extends TaskData {
  const FallingLettersTaskData({
    required super.prompt,
    required this.letterCounts,
    required this.language,
    this.displayCase = MatchingTextCase.uppercase,
    this.config = const FallingLettersConfig(),
  });

  /// Кожна літера повторюється стільки разів, скільки вказано.
  /// Приклад: {'q': 9, 'g': 7}.
  factory FallingLettersTaskData.uniform({
    required TaskPrompt prompt,
    required Iterable<String> letters,
    required int repeat,
    required Language language,
    MatchingTextCase displayCase = MatchingTextCase.uppercase,
    FallingLettersConfig config = const FallingLettersConfig(),
  }) {
    return FallingLettersTaskData(
      prompt: prompt,
      letterCounts: {for (final letter in letters) letter: repeat},
      language: language,
      displayCase: displayCase,
      config: config,
    );
  }

  final Map<String, int> letterCounts;
  final Language language;

  /// Регістр, у якому літери показуються на бульбашках.
  final MatchingTextCase displayCase;
  final FallingLettersConfig config;
}
