import 'dart:math';

import '../../../domain/task_data/slot_assembly_read_aloud.dart';
import '../../../domain/task_data/task_data.dart';
import '../../../domain/task_data/word_input_task_data.dart';
import '../../../domain/tasks/content/audio_content.dart';
import '../../../domain/tasks/content/prompts.dart';
import '../../../domain/tasks/content/target_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/tasks/content/task_prompt.dart';
import '../../../domain/word_content/alphabets.dart';
import '../../../domain/word_content/audio_paths.dart';
import '../../../domain/word_content/language.dart';
import '../../../domain/word_content/word_bank.dart';
import '../../../domain/word_content/word_filter.dart';
import '../../../domain/word_content/word_text.dart';
import '../task_data_generator.dart';
import 'matching_text_case.dart';
import 'slot_assembly_letters.dart';
import 'word_target_selector.dart';

/// Генератор завдань «набери слово» зі слів банку.
/// Мови, фільтр і типи цілі такі самі, як у SlotAssembly.
class WordInputTaskDataGenerator extends TaskDataGenerator {
  WordInputTaskDataGenerator({
    required this.bank,
    required this.taskCount,
    required this.targetType,
    this.distractorCount = 3,
    this.filter = const WordFilter(),
    this.language = Language.uk,
    this.targetLanguage,
    this.targetAudioLanguage,
    this.targetEffect,
    this.targetFontSize,
    this.targetFrame = TargetFrame.auto,
    this.textCase = MatchingTextCase.unchanged,
    this.promptContent = const [PromptTextContent(Prompts.typeWord)],
    this.keyMode = WordInputKeyMode.unique,
    this.displayCase = MatchingTextCase.uppercase,
    Map<String, String> letterAudio = const {},
    this.readAloud = false,
    this.printDiagnostics = true,
    Random? random,
  }) : letterAudio = Map.unmodifiable({
         for (final entry in letterAudio.entries)
           if (entry.value.trim().isNotEmpty)
             normalizeWordKey(entry.key): AudioContent.fixed(
               AudioPaths.resolvePronunciation(entry.value.trim()),
             ),
       }),
       _random = random ?? Random();

  final WordBank bank;
  final int taskCount;
  final WordTargetType targetType;

  /// Скільки зайвих літер з абетки (не більше maxDistractors).
  final int distractorCount;

  final WordFilter filter;
  final Language language;
  final Language? targetLanguage;
  final Language? targetAudioLanguage;
  final TargetEffectConfig? targetEffect;
  final double? targetFontSize;
  final TargetFrame targetFrame;

  /// Регістр слова в цілі.
  final MatchingTextCase textCase;

  final List<TaskContent> promptContent;
  final WordInputKeyMode keyMode;

  /// Регістр літер у слотах і на клавішах.
  final MatchingTextCase displayCase;

  /// Літера → озвучка. Літера без озвучки мовчить.
  final Map<String, AudioContent> letterAudio;

  /// Після правильної відповіді озвучити літери й слово.
  final bool readAloud;

  final bool printDiagnostics;
  final Random _random;

  @override
  List<TaskData> generate() {
    if (taskCount < 1) {
      throw ArgumentError.value(taskCount, 'taskCount', 'Must be at least 1.');
    }
    if (distractorCount < 0) {
      throw ArgumentError.value(
        distractorCount,
        'distractorCount',
        'Must not be negative.',
      );
    }

    final selection =
        WordTargetSelector(
          targetType: targetType,
          filter: filter,
          language: language,
          targetLanguage: targetLanguage,
          targetAudioLanguage: targetAudioLanguage,
          textCase: textCase,
        ).select(
          bank,
          unitsStage: 'літери',
          hasUnits: (m) =>
              SlotAssemblyLetters.split(m.entry.word, language) != null,
        );

    final matches = selection.pick(
      count: taskCount,
      random: _random,
      label: 'WordInput [${targetType.name}]',
      printDiagnostics: printDiagnostics,
    );

    return [
      for (final match in matches)
        WordInputTaskData(
          prompt: TaskPrompt(
            content: promptContent,
            target: TargetContent(
              target: selection.targets[match.record.id]!,
              effect: targetEffect,
              fontSize: targetFontSize,
              frame: targetFrame,
            ),
          ),
          answerLetters: SlotAssemblyLetters.split(match.entry.word, language)!,
          // Літери самого слова відсіє TopicAttemptGenerator.
          distractorPool: Alphabets.of(language),
          distractorCount: distractorCount,
          keyMode: keyMode,
          displayCase: displayCase,
          language: language,
          letterAudio: letterAudio,
          readAloud: readAloud
              ? SlotAssemblyReadAloud(
                  wordAudio: WordTargetSelector.wordAudio(match.entry),
                )
              : null,
        ),
    ];
  }
}
