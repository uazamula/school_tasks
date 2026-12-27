import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

import '../tasks/content/audio_content.dart';
import 'slot_assembly_read_aloud.dart';

/// Які літери є на клавіатурі.
enum WordInputLetters { wordOnly, withDistractors }

/// Поведінка клавіш.
/// unique: одна клавіша на кожну різну літеру, після натискання не гасне
/// (літеру можна вводити знову).
/// consumable: одна клавіша на кожне входження літери, після натискання
/// гасне, а Backspace її повертає.
enum WordInputKeyMode { unique, consumable }

/// Дані завдання «набери слово».
class WordInputTaskData extends TaskData {
  WordInputTaskData({
    required super.prompt,
    required List<String> answerLetters,
    List<String> distractorPool = const [],
    this.distractorCount,
    this.keyMode = WordInputKeyMode.unique,
    this.displayCase = MatchingTextCase.uppercase,
    this.language = Language.uk,
    this.letterAudio = const {},
    this.readAloud,
  }) : answerLetters = List.unmodifiable(answerLetters),
       distractorPool = List.unmodifiable(distractorPool),
       assert(answerLetters.isNotEmpty),
       assert(distractorCount == null || distractorCount >= 0);

  /// Захист від надмірної кількості дистракторів на клавіатурі.
  static const int maxDistractors = 10;

  /// Літери слова в нижньому регістрі.
  final List<String> answerLetters;

  /// Пул літер-дистракторів (нижній регістр). Літери, що є у слові,
  /// на клавіатуру не потрапляють.
  final List<String> distractorPool;

  /// Скільки дистракторів узяти з пулу на кожну спробу.
  /// null — усі літери пулу (для списку, який задав автор).
  final int? distractorCount;

  final WordInputKeyMode keyMode;

  /// Регістр відображення літер (порівняння завжди в нижньому).
  final MatchingTextCase displayCase;

  final Language language;

  /// Літера (нижній регістр) → озвучка.
  final Map<String, AudioContent> letterAudio;

  /// null: без озвучення після відповіді.
  final SlotAssemblyReadAloud? readAloud;
}
