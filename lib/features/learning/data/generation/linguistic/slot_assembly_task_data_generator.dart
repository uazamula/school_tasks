import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../domain/task_data/slot_assembly_read_aloud.dart';
import '../../../domain/task_data/slot_assembly_task_data.dart';
import '../../../domain/task_data/slot_assembly_ui_config.dart';
import '../../../domain/task_data/task_data.dart';
import '../../../domain/tasks/content/audio_content.dart';
import '../../../domain/tasks/content/prompts.dart';
import '../../../domain/tasks/content/target_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/tasks/content/task_prompt.dart';
import '../../../domain/tasks/interactions/slot_assembly_interaction_mode.dart';
import '../../../domain/word_content/audio_paths.dart';
import '../../../domain/word_content/language.dart';
import '../../../domain/word_content/wildcard_pattern.dart';
import '../../../domain/word_content/word_bank.dart';
import '../../../domain/word_content/word_filter.dart';
import '../../../domain/word_content/word_text.dart';
import '../task_data_generator.dart';
import 'matching_text_case.dart';
import 'slot_assembly_distractors.dart';
import 'slot_assembly_letters.dart';
import 'word_target_selector.dart';

typedef SlotAssemblyTargetType = WordTargetType;

/// Як добираються хибні склади (дистрактори).
enum SlotAssemblyDistractorMode {
  /// Випадкові склади з пулу `syllableAudio`, відфільтрованого маскою
  /// дистракторів (за замовчуванням — маска складу з фільтра).
  pool,

  /// Для кожного правильного складу беруться найбільш схожі склади з пулу
  /// (найменша редакційна відстань): «ра» → «ро», «ре», «ба».
  /// Маска дистракторів застосовується лише якщо задана явно.
  similarToCorrect,
}

/// З чого складається слово.
enum SlotAssemblyUnit {
  /// Зі складів: склади слова, дистрактори з пулу `syllableAudio`.
  syllable,

  /// З літер: кожна графема слова це слот, дистрактори з абетки мови.
  /// Не діють `syllableAudio`, `distractorPattern`, `distractorMode`,
  /// `requireSyllableAudio`.
  letter,
}

/// Генератор завдань SlotAssembly зі слів банку.
///
/// Мови. [language] це мова слова, яке складають зі складів (М1): за нею
/// працюють фільтр, склади, їх озвучка й дистрактори. Ціль (слово чи аудіо)
/// може бути іншою мовою (М2): [targetLanguage] для слова в цілі,
/// [targetAudioLanguage] для аудіо в цілі. Потрібні мови додаються у фільтр
/// автоматично, слова без перекладу відсіюються.
///
/// Приклад «бачимо турецьке слово й чуємо його, складаємо українське»:
/// ```dart
/// SlotAssemblyTaskDataGenerator(
///   bank: bank,
///   taskCount: 3,
///   wrongAnswerCount: 3,
///   language: Language.uk,
///   targetLanguage: Language.tr,
///   targetType: SlotAssemblyTargetType.wordWithAudio,
///   syllableAudio: syllableAudioUk,
/// )
/// ```
class SlotAssemblyTaskDataGenerator extends TaskDataGenerator {
  SlotAssemblyTaskDataGenerator({
    required this.bank,
    required this.taskCount,
    required this.wrongAnswerCount,
    required this.targetType,
    this.filter = const WordFilter(),
    this.language = Language.uk,
    this.targetLanguage,
    this.targetAudioLanguage,
    this.distractorPattern,
    this.distractorMode = SlotAssemblyDistractorMode.pool,
    this.targetEffect,
    this.targetFontSize,
    this.promptContent = const [PromptTextContent(Prompts.buildWord)],
    this.unit = SlotAssemblyUnit.syllable,
    this.textCase,
    Map<String, String> letterAudio = const {},
    Map<String, String> syllableAudio = const {},
    this.syllableHasSound = true,
    this.requireSyllableAudio = true,
    this.uiConfig = const SlotAssemblyUiConfig(),
    this.requiresSequentialSelection = true,
    this.interactionMode = const PressForSlotInteractionMode(),
    this.printDiagnostics = true,
    this.matchDistractorLength = false,
    this.readAloud = false,
    this.targetFrame = TargetFrame.auto,
    Random? random,
  }) : syllableAudio = Map.unmodifiable({
         for (final entry in syllableAudio.entries)
           normalizeWordKey(entry.key): entry.value,
       }),
       letterAudio = Map.unmodifiable({
         for (final entry in letterAudio.entries)
           normalizeWordKey(entry.key): entry.value,
       }),
       _random = random ?? Random();

  final WordBank bank;
  final Random _random;

  final int taskCount;
  final int wrongAnswerCount;

  /// Фільтр слів (маска складу, позиція, теги, довжини тощо).
  final WordFilter filter;

  final SlotAssemblyTargetType targetType;

  /// Мова слова, яке складають (М1).
  final Language language;

  /// Мова слова в цілі (типи word і wordWithAudio). null — основна.
  final Language? targetLanguage;

  /// Мова аудіо в цілі (типи imageWithAudio, wordWithAudio, audio).
  /// null — [targetLanguage], а якщо й вона не задана, основна.
  final Language? targetAudioLanguage;

  /// Маска складів-дистракторів. Якщо null:
  /// - режим [SlotAssemblyDistractorMode.pool] використовує маску складу
  ///   з [filter] (або всі склади, якщо її теж немає);
  /// - режим [SlotAssemblyDistractorMode.similarToCorrect] не обмежує пул.
  final String? distractorPattern;
  final SlotAssemblyDistractorMode distractorMode;

  /// Ефект цілі (saturation — для зображень, glow — для тексту).
  /// null — без ефекту. Кількість кроків за замовчуванням
  /// дорівнює кількості складів слова.
  final TargetEffectConfig? targetEffect;

  /// Розмір шрифта цілі, якщо вона текстова. null — стандартний.
  final double? targetFontSize;

  final SlotAssemblyUnit unit;

  /// Регістр складів і слова в цілі. null: склади й ціль без змін,
  /// літери в нижньому регістрі.
  final MatchingTextCase? textCase;

  /// Літера (нормалізована) → файл озвучки. Необов'язкова: літера без
  /// озвучки просто мовчить.
  final Map<String, String> letterAudio;

  MatchingTextCase get _wordCase => textCase ?? MatchingTextCase.unchanged;

  /// Контент умови завдання (текст, аудіо тощо). Ціль (target)
  /// сюди не входить: вона визначається [targetType], [targetEffect]
  /// і [targetFontSize].
  final List<TaskContent> promptContent;

  /// Склад (нормалізований) → файл озвучки. Це також пул дистракторів.
  final Map<String, String> syllableAudio;
  final bool syllableHasSound;

  /// Якщо true і [syllableHasSound] увімкнено, слова, у яких хоча б
  /// один склад не має озвучки, пропускаються.
  final bool requireSyllableAudio;

  final SlotAssemblyUiConfig uiConfig;
  final bool requiresSequentialSelection;
  final SlotAssemblyInteractionMode interactionMode;

  /// Друкувати воронку відбору в консоль (лише в debug).
  final bool printDiagnostics;

  /// Дистрактори лише тієї ж довжини, що й склади слова.
  /// Для [SlotAssemblyUnit.letter] не діє.
  final bool matchDistractorLength;

  /// Після складання озвучити склади (літери) і все слово.
  final bool readAloud;

  /// Чи класти під ціль кубик.
  final TargetFrame targetFrame;

  @override
  List<TaskData> generate() {
    if (taskCount < 1) {
      throw ArgumentError.value(taskCount, 'taskCount', 'Must be at least 1.');
    }

    if (wrongAnswerCount < 0) {
      throw ArgumentError.value(
        wrongAnswerCount,
        'wrongAnswerCount',
        'Must not be negative.',
      );
    }

    final selection = _select();
    final matches = selection.words.pick(
      count: taskCount,
      random: _random,
      label: 'SlotAssembly [${targetType.name}]',
      printDiagnostics: printDiagnostics,
    );

    return List<SlotAssemblyTaskData<TaskContent>>.generate(matches.length, (
      index,
    ) {
      final match = matches[index];

      final List<TaskContent> correctAnswers;
      final List<TaskContent> wrongAnswers;

      if (unit == SlotAssemblyUnit.letter) {
        final letters = SlotAssemblyLetters.split(match.entry.word, language)!;

        // Одна літера — один об'єкт: повтори («мама») збігаються за
        // ідентичністю, навіть якщо TextContent не має ==.
        final cache = <String, TaskContent>{};
        TaskContent contentOf(String letter) =>
            cache.putIfAbsent(letter, () => _createLetterContent(letter));

        correctAnswers = letters.map(contentOf).toList();
        final available = SlotAssemblyLetters.distractorCandidates(
          letters,
          language,
        ).length;

        wrongAnswers = SlotAssemblyLetters.pickDistractors(
          wordLetters: letters,
          language: language,
          count: min(wrongAnswerCount, available),
          random: _random,
        ).map(contentOf).toList();
      } else {
        final syllables = match.entry.syllables;

        // Усі склади вибраного слова є правильними відповідями.
        correctAnswers = syllables.map(_createSyllableContent).toList();
        wrongAnswers = _pickDistractors(
          syllables,
          selection.pool,
        ).map(_createSyllableContent).toList();
      }
      if (kDebugMode && wrongAnswers.length < wrongAnswerCount) {
        debugPrint(
          'SlotAssembly "${match.entry.word}": дистракторів '
          '${wrongAnswers.length} з $wrongAnswerCount.',
        );
      }
      return SlotAssemblyTaskData<TaskContent>(
        prompt: TaskPrompt(
          content: promptContent,
          target: TargetContent(
            effect: targetEffect,
            fontSize: targetFontSize,
            frame: targetFrame,
            target: selection.words.targets[match.record.id]!,
          ),
        ),
        correctAnswers: List.unmodifiable(correctAnswers),
        wrongAnswers: List.unmodifiable(wrongAnswers),
        wrongAnswerCount: wrongAnswers.length,
        uiConfig: uiConfig,
        requiresSequentialSelection: requiresSequentialSelection,
        interactionMode: interactionMode,
        readAloud: readAloud ? _createReadAloud(match) : null,
      );
    });
  }

  SlotAssemblyReadAloud _createReadAloud(WordMatch match) =>
      SlotAssemblyReadAloud(
        wordAudio: WordTargetSelector.wordAudio(match.entry),
      );

  /// Воронка відбору без генерації завдань і без винятків:
  /// показує, скільки слів лишається після кожного етапу.
  WordFilterResult diagnose() => _select().words.funnel;

  // ---------------------------------------------------------------------
  // Відбір слів
  // ---------------------------------------------------------------------

  _Selection _select() {
    final isLetters = unit == SlotAssemblyUnit.letter;
    final needsSyllableAudio =
        !isLetters && syllableHasSound && requireSyllableAudio;

    final words =
        WordTargetSelector(
          targetType: targetType,
          filter: needsSyllableAudio
              ? filter.copyWith(
                  requireSyllableAudio: SyllableAudioRequirement.all,
                )
              : filter,
          language: language,
          targetLanguage: targetLanguage,
          targetAudioLanguage: targetAudioLanguage,
          textCase: _wordCase,
        ).select(
          bank,
          syllableAudio: syllableAudio,
          unitsStage: isLetters ? 'літери' : 'склади',
          hasUnits: isLetters
              ? (m) => SlotAssemblyLetters.split(m.entry.word, language) != null
              : (m) =>
                    m.entry.syllables.isNotEmpty &&
                    m.entry.syllables.every((s) => s.trim().isNotEmpty),
        );

    return _Selection(
      words: words,
      pool: isLetters ? const {} : _createDistractorPool(),
    );
  }
  // ---------------------------------------------------------------------
  // Дистрактори
  // ---------------------------------------------------------------------

  String? get _effectiveDistractorPattern {
    if (distractorPattern != null) return distractorPattern;

    return switch (distractorMode) {
      SlotAssemblyDistractorMode.pool => filter.syllablePattern,
      SlotAssemblyDistractorMode.similarToCorrect => null,
    };
  }

  /// Пул дистракторів: нормалізований склад → склад з озвучкою.
  Map<String, String> _createDistractorPool() {
    final pattern = _effectiveDistractorPattern;

    if (pattern != null && pattern.trim().isEmpty) {
      throw ArgumentError.value(
        pattern,
        'distractorPattern',
        'Must not be empty.',
      );
    }

    final result = <String, String>{};

    for (final entry in syllableAudio.entries) {
      final syllable = entry.key.trim();
      final audioPath = entry.value.trim();

      if (syllable.isEmpty || audioPath.isEmpty) continue;

      if (pattern != null && !WildcardPattern.matches(syllable, pattern)) {
        continue;
      }

      result.putIfAbsent(normalizeWordKey(syllable), () => syllable);
    }

    return result;
  }

  /// Вибирає рівно [wrongAnswerCount] унікальних хибних складів.
  List<String> _pickDistractors(
    List<String> correctSyllables,
    Map<String, String> pool,
  ) {
    if (wrongAnswerCount == 0) return const [];

    final correctKeys = correctSyllables.map(normalizeWordKey).toSet();

    final available = SlotAssemblyDistractors.candidates(
      correctKeys: correctKeys,
      pool: pool,
      matchLength: matchDistractorLength,
      pattern: _effectiveDistractorPattern,
    );

    switch (distractorMode) {
      case SlotAssemblyDistractorMode.pool:
        available.shuffle(_random);
        return available.take(wrongAnswerCount).map((e) => e.value).toList();

      case SlotAssemblyDistractorMode.similarToCorrect:
        return _pickSimilarDistractors(correctKeys.toList(), available);
    }
  }

  /// Для кожного правильного складу складає рейтинг схожості, потім по колу
  /// бере по одному найближчому складу, поки не набере потрібну кількість.
  List<String> _pickSimilarDistractors(
    List<String> correctKeys,
    List<MapEntry<String, String>> available,
  ) {
    final rankings = [
      for (final correct in correctKeys)
        ([
          for (final candidate in available)
            (
              candidate: candidate,
              distance: _editDistance(correct, candidate.key),
              tie: _random.nextInt(1 << 30),
            ),
        ]..sort((a, b) {
          final byDistance = a.distance.compareTo(b.distance);
          return byDistance != 0 ? byDistance : a.tie.compareTo(b.tie);
        })),
    ];

    final cursors = List<int>.filled(rankings.length, 0);
    final chosenKeys = <String>{};
    final result = <String>[];

    while (result.length < wrongAnswerCount) {
      var progressed = false;

      for (var i = 0; i < rankings.length; i++) {
        if (result.length >= wrongAnswerCount) break;

        final ranking = rankings[i];

        while (cursors[i] < ranking.length &&
            chosenKeys.contains(ranking[cursors[i]].candidate.key)) {
          cursors[i]++;
        }

        if (cursors[i] >= ranking.length) continue;

        final pick = ranking[cursors[i]++].candidate;
        chosenKeys.add(pick.key);
        result.add(pick.value);
        progressed = true;
      }

      if (!progressed) break;
    }

    result.shuffle(_random);
    return result;
  }

  /// Редакційна відстань Левенштейна між двома рядками.
  static int _editDistance(String a, String b) {
    final x = a.runes.toList();
    final y = b.runes.toList();

    var previous = List<int>.generate(y.length + 1, (i) => i);

    for (var i = 1; i <= x.length; i++) {
      final current = List<int>.filled(y.length + 1, 0);
      current[0] = i;

      for (var j = 1; j <= y.length; j++) {
        final cost = x[i - 1] == y[j - 1] ? 0 : 1;
        current[j] = min(
          min(current[j - 1] + 1, previous[j] + 1),
          previous[j - 1] + cost,
        );
      }

      previous = current;
    }

    return previous[y.length];
  }

  // ---------------------------------------------------------------------
  // Контент
  // ---------------------------------------------------------------------

  TaskContent _createSyllableContent(String syllable) {
    final formattedSyllable = _wordCase.format(syllable, language);

    if (!syllableHasSound) {
      return TextContent(formattedSyllable);
    }

    final audioPath = syllableAudio[normalizeWordKey(syllable)]?.trim();

    if (audioPath == null || audioPath.isEmpty) {
      return TextContent(formattedSyllable);
    }

    return TextContent(
      formattedSyllable,
      audio: AudioContent.fixed(AudioPaths.resolvePronunciation(audioPath)),
    );
  }

  TaskContent _createLetterContent(String letter) {
    final text = (textCase ?? MatchingTextCase.lowercase).format(
      letter,
      language,
    );

    final audioPath = letterAudio[normalizeWordKey(letter)]?.trim();

    if (audioPath == null || audioPath.isEmpty) {
      return TextContent(text);
    }

    return TextContent(
      text,
      audio: AudioContent.fixed(AudioPaths.resolvePronunciation(audioPath)),
    );
  }
}

/// Результат відбору: слова з воронкою, цілі та пул дистракторів.
class _Selection {
  const _Selection({required this.words, required this.pool});

  final WordTargetSelection words;

  /// Нормалізований склад → склад з озвучкою.
  final Map<String, String> pool;
}
