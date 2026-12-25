import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../domain/task_data/matching_button_config.dart';
import '../../../domain/task_data/matching_task_data.dart';
import '../../../domain/task_data/task_data.dart';
import '../../../domain/tasks/content/audio_content.dart';
import '../../../domain/tasks/content/matching_pair.dart';
import '../../../domain/tasks/content/matching_pair_picker.dart';
import '../../../domain/tasks/content/math_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/tasks/content/task_prompt.dart';
import '../../../domain/word_content/audio_paths.dart';
import '../../../domain/word_content/language.dart';
import '../../../domain/word_content/syllable_search_position.dart';
import '../../../domain/word_content/word_bank.dart';
import '../../../domain/word_content/word_entry.dart';
import '../../../domain/word_content/word_filter.dart';
import '../../../domain/word_content/word_text.dart';
import '../task_data_generator.dart';
import 'matching_column_element.dart';
import 'matching_text_case.dart';
import 'word_parts.dart';
import 'word_picture.dart';

/// Генератор завдань Matching зі слів банку.
///
/// Мови. [language] це основна мова (М1): за нею працюють маска слова й
/// складу, склади, озвучка складів. Слово в колонці та аудіо слова можуть
/// бути іншою мовою (М2): [leftColumnLanguage], [rightColumnLanguage],
/// [leftAudioLanguage], [rightAudioLanguage]. Якщо не вказано, колонка
/// використовує [language], а мова аудіо збігається з мовою колонки.
/// Потрібні мови додаються у фільтр автоматично, слова без перекладу
/// відсіюються. Склади завжди основної мови.
///
/// Приклад «слово М1 + слово М2»:
/// ```dart
/// SyllableMatchingTaskDataGenerator(
///   bank: bank,
///   taskCount: 3,
///   pairCount: 4,
///   language: Language.uk,
///   leftColumnElement: MatchingColumnElement.word,
///   rightColumnElement: MatchingColumnElement.word,
///   rightColumnLanguage: Language.tr,
///   rightColumnAudio: MatchingColumnAudio.word,
/// )
/// ```
///
/// Приклад «слово М1 + аудіо М2»: колонка зліва слово uk, зліва ж
/// `leftColumnAudio: MatchingColumnAudio.word` і `leftAudioLanguage:
/// Language.tr`.
class SyllableMatchingTaskDataGenerator extends TaskDataGenerator {
  SyllableMatchingTaskDataGenerator({
    required this.bank,
    required this.taskCount,
    required this.pairCount,
    this.filter = const WordFilter(),
    this.language = Language.uk,
    this.buttonConfig,
    this.prompt = const TaskPrompt(content: [TextContent('Зістав елементи')]),
    this.leftColumnElement = MatchingColumnElement.image,
    this.rightColumnElement = MatchingColumnElement.syllable,
    this.leftColumnAudio = MatchingColumnAudio.none,
    this.rightColumnAudio = MatchingColumnAudio.none,
    this.leftColumnLanguage,
    this.rightColumnLanguage,
    this.leftAudioLanguage,
    this.rightAudioLanguage,
    this.swapColumns = false,
    this.textCase = MatchingTextCase.unchanged,
    this.partPosition = SyllableSearchPosition.any,
    Map<String, String> syllableAudio = const {},
    this.printDiagnostics = true,
    Random? random,
  }) : syllableAudio = Map.unmodifiable({
         for (final entry in syllableAudio.entries)
           normalizeWordKey(entry.key): entry.value,
       }),
       _random = random ?? Random() {
    _validateColumnConfiguration(
      leftColumnElement,
      leftColumnAudio,
      'leftColumn',
    );
    _validateColumnConfiguration(
      rightColumnElement,
      rightColumnAudio,
      'rightColumn',
    );
    _validateLanguages();
    _validateParts();
  }

  final WordBank bank;
  final Random _random;

  final int taskCount;
  final int pairCount;

  /// Фільтр слів (маска складу, позиція, теги, довжини тощо).
  final WordFilter filter;

  /// Основна мова (М1).
  final Language language;
  final MatchingButtonConfig? buttonConfig;
  final TaskPrompt prompt;

  final MatchingColumnElement leftColumnElement;
  final MatchingColumnElement rightColumnElement;

  final MatchingColumnAudio leftColumnAudio;
  final MatchingColumnAudio rightColumnAudio;

  /// Мова слова в лівій колонці. null — основна.
  final Language? leftColumnLanguage;

  /// Мова слова в правій колонці. null — основна.
  final Language? rightColumnLanguage;

  /// Мова озвучки лівої колонки. null — мова самої колонки.
  /// Для озвучки складів не використовується (склади лише основної мови).
  final Language? leftAudioLanguage;

  /// Мова озвучки правої колонки. null — мова самої колонки.
  final Language? rightAudioLanguage;

  final bool swapColumns;
  final MatchingTextCase textCase;

  /// Склад основної мови (нормалізований) → файл озвучки.
  final Map<String, String> syllableAudio;

  /// Друкувати воронку відбору в консоль (лише в debug).
  final bool printDiagnostics;

  Language get _leftLang => leftColumnLanguage ?? language;

  Language get _rightLang => rightColumnLanguage ?? language;

  Language get _leftAudioLang => leftAudioLanguage ?? _leftLang;

  Language get _rightAudioLang => rightAudioLanguage ?? _rightLang;

  /// Які склади чи літери слова можуть потрапити в пару.
  final SyllableSearchPosition partPosition;

  bool _uses(MatchingColumnElement element, MatchingColumnAudio audio) =>
      leftColumnElement == element ||
      rightColumnElement == element ||
      leftColumnAudio == audio ||
      rightColumnAudio == audio;

  bool get _usesLetters =>
      _uses(MatchingColumnElement.letter, MatchingColumnAudio.letter);

  bool get _usesSyllables =>
      _uses(MatchingColumnElement.syllable, MatchingColumnAudio.syllable);

  WordPartKind? get _partKind => _usesLetters
      ? WordPartKind.letter
      : _usesSyllables
      ? WordPartKind.syllable
      : null;

  void _validateParts() {
    if (_usesLetters && _usesSyllables) {
      throw ArgumentError('Syllables and letters cannot be mixed.');
    }

    if (_partKind == null && partPosition != SyllableSearchPosition.any) {
      throw ArgumentError('partPosition needs syllables or letters.');
    }
  }

  /// Мови, крім основної, які потрібні для слів у колонках і в аудіо.
  Set<Language> get _extraLanguages => {
    if (leftColumnElement == MatchingColumnElement.word) _leftLang,
    if (rightColumnElement == MatchingColumnElement.word) _rightLang,
    if (leftColumnAudio == MatchingColumnAudio.word) _leftAudioLang,
    if (rightColumnAudio == MatchingColumnAudio.word) _rightAudioLang,
  }..remove(language);

  static void _validateColumnConfiguration(
    MatchingColumnElement element,
    MatchingColumnAudio audio,
    String columnName,
  ) {
    if (element == MatchingColumnElement.none &&
        audio == MatchingColumnAudio.none) {
      throw ArgumentError('$columnName must have a visible element or audio.');
    }
  }

  /// Склади, літери та їх озвучка завжди основної мови.
  void _validateLanguages() {
    void check(String name, bool isPart, Language? explicitLanguage) {
      if (isPart && explicitLanguage != null && explicitLanguage != language) {
        throw ArgumentError(
          '$name: syllables and letters use the main language ($language).',
        );
      }
    }

    bool isPartElement(MatchingColumnElement e) =>
        e == MatchingColumnElement.syllable ||
        e == MatchingColumnElement.letter;

    bool isPartAudio(MatchingColumnAudio a) =>
        a == MatchingColumnAudio.syllable || a == MatchingColumnAudio.letter;

    check(
      'leftColumnLanguage',
      isPartElement(leftColumnElement),
      leftColumnLanguage,
    );
    check(
      'rightColumnLanguage',
      isPartElement(rightColumnElement),
      rightColumnLanguage,
    );
    check('leftAudioLanguage', isPartAudio(leftColumnAudio), leftAudioLanguage);
    check(
      'rightAudioLanguage',
      isPartAudio(rightColumnAudio),
      rightAudioLanguage,
    );
  }

  @override
  List<TaskData> generate() {
    if (taskCount < 1) {
      throw ArgumentError.value(taskCount, 'taskCount', 'Must be at least 1.');
    }

    if (pairCount < 1) {
      throw ArgumentError.value(pairCount, 'pairCount', 'Must be at least 1.');
    }

    final selection = _select();
    final pairs = selection.pairs;

    if (kDebugMode && printDiagnostics) {
      final rules = selection.funnel.rulesReport;
      debugPrint(
        'SyllableMatching: ${selection.funnel.funnel} '
        '(потрібно пар: $pairCount)'
        '${rules.isEmpty ? '' : '\n$rules'}',
      );
    }

    if (pairs.isEmpty) {
      throw StateError(
        'No matching pairs found for the selected configuration. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    if (pairCount > pairs.length) {
      throw StateError(
        'Requested $pairCount pairs, but only ${pairs.length} '
        'eligible pairs are available. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    if (_partKind != null &&
        pickUnambiguousPairs(pairs, pairCount, _random) == null) {
      throw StateError(
        'Cannot pick $pairCount pairs with unambiguous word parts. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    return List<MatchingTaskData>.generate(
      taskCount,
      (_) => MatchingTaskData(
        prompt: prompt,
        pairs: List.unmodifiable(pairs),
        pairCount: pairCount,
        buttonConfig: buttonConfig,
      ),
    );
  }

  /// Воронка відбору без генерації завдань і без винятків:
  /// показує, скільки слів лишається після кожного етапу.
  WordFilterResult diagnose() => _select().funnel;

  // ---------------------------------------------------------------------
  // Відбір слів і побудова пар
  // ---------------------------------------------------------------------

  _Selection _select() {
    final pairsByConceptId = <String, MatchingPair>{};

    final needsImage =
        leftColumnElement == MatchingColumnElement.image ||
        rightColumnElement == MatchingColumnElement.image;

    // Якщо озвучка потрібна для складу, обираємо лише серед складів,
    // які її мають.
    final needsSyllableAudio =
        leftColumnAudio == MatchingColumnAudio.syllable ||
        rightColumnAudio == MatchingColumnAudio.syllable;

    var effectiveFilter = filter;

    // Слова без потрібного перекладу відсіюються.
    final extraLanguages = _extraLanguages;
    if (extraLanguages.isNotEmpty) {
      effectiveFilter = effectiveFilter.copyWith(
        requiredLanguages: {
          ...effectiveFilter.requiredLanguages,
          ...extraLanguages,
        },
      );
    }

    if (needsSyllableAudio &&
        effectiveFilter.requireSyllableAudio == SyllableAudioRequirement.none) {
      effectiveFilter = effectiveFilter.copyWith(
        requireSyllableAudio: SyllableAudioRequirement.matching,
      );
    }

    final kind = _partKind;

    if (kind == WordPartKind.letter) {
      effectiveFilter = effectiveFilter.copyWith(onlyAlphabetLetters: true);
    }

    var funnel = effectiveFilter.apply(
      bank,
      language,
      syllableAudio: syllableAudio,
    );

    // Зображення є обов'язковим лише для конфігурацій, які його показують.
    if (needsImage) {
      funnel = funnel.refine('зображення', (m) => m.concept.hasPicture);
    }

    // Потрібен хоча б один непорожній склад.
    if (kind == WordPartKind.syllable) {
      funnel = funnel.transform('склади', (m) {
        final syllables = m.syllables
            .where((s) => s.trim().isNotEmpty)
            .toList();
        return syllables.isEmpty ? null : m.withSyllables(syllables);
      });
    }

    final needsPartAudio =
        needsSyllableAudio ||
        leftColumnAudio == MatchingColumnAudio.letter ||
        rightColumnAudio == MatchingColumnAudio.letter;

    // Якщо для обраної конфігурації бракує потрібного аудіо
    // або іншого ресурсу, цей запис не використовується.
    funnel = funnel.refine('ресурси пар', (m) {
      String? part;
      var fittingKeys = const <String>{};

      if (kind != null) {
        final inPosition = partPosition.select(
          wordParts(
            word: m.entry.word,
            syllables: m.entry.syllables,
            kind: kind,
            language: language,
          ),
        );

        // Для складів враховуємо маску та інші правила фільтра.
        final allowed = {for (final s in m.syllables) normalizeWordKey(s)};

        final candidates = [
          for (final p in inPosition)
            if ((kind == WordPartKind.letter ||
                    allowed.contains(normalizeWordKey(p))) &&
                (!needsPartAudio ||
                    (syllableAudio[normalizeWordKey(p)]?.trim().isNotEmpty ??
                        false)))
              p,
        ];

        if (candidates.isEmpty) return false;

        part = candidates[_random.nextInt(candidates.length)];
        fittingKeys = {for (final p in inPosition) normalizeWordKey(p)};
      }

      final leftContent = _createColumnContent(
        match: m,
        part: part,
        element: leftColumnElement,
        audio: leftColumnAudio,
        columnLanguage: _leftLang,
        audioLanguage: _leftAudioLang,
      );

      final rightContent = _createColumnContent(
        match: m,
        part: part,
        element: rightColumnElement,
        audio: rightColumnAudio,
        columnLanguage: _rightLang,
        audioLanguage: _rightAudioLang,
      );

      if (leftContent == null || rightContent == null) return false;

      pairsByConceptId[m.record.id] = MatchingPair(
        left: swapColumns ? rightContent : leftContent,
        right: swapColumns ? leftContent : rightContent,
        partKey: part == null ? null : normalizeWordKey(part),
        fittingKeys: fittingKeys,
      );
      return true;
    });
    // Обидві сторони пари не мають збігатися
    // (наприклад, однакове слово в двох мовах: radar / radar).
    funnel = funnel.refine('збіг колонок', (m) {
      final pair = pairsByConceptId[m.record.id]!;
      return _contentKey(pair.left) != _contentKey(pair.right);
    });

    return _Selection(
      funnel: funnel,
      pairs: [for (final m in funnel.matches) pairsByConceptId[m.record.id]!],
    );
  }

  // ---------------------------------------------------------------------
  // Контент
  // ---------------------------------------------------------------------

  /// Слово потрібною мовою: основну беремо з відбору, іншу з запису.
  WordEntry? _entryFor(WordMatch match, Language lang) =>
      lang == language ? match.entry : match.record.entry(lang);

  TaskContent? _createColumnContent({
    required WordMatch match,
    required String? part,
    required MatchingColumnElement element,
    required MatchingColumnAudio audio,
    required Language columnLanguage,
    required Language audioLanguage,
  }) {
    TaskContent? visibleContent;

    switch (element) {
      case MatchingColumnElement.none:
        visibleContent = null;
        break;

      case MatchingColumnElement.image:
        // Зображення, а за його відсутності — емодзі.
        visibleContent = createPictureContent(
          match.concept,
          source: filter.pictureSource,
        );
        if (visibleContent == null) {
          return null;
        }
        break;

      case MatchingColumnElement.word:
        final entry = _entryFor(match, columnLanguage);
        if (entry == null) {
          return null;
        }
        visibleContent = TextContent(
          textCase.format(entry.word, columnLanguage),
        );
        break;

      case MatchingColumnElement.syllable:
      case MatchingColumnElement.letter:
        visibleContent = TextContent(textCase.format(part!, language));
        break;
    }

    if (audio == MatchingColumnAudio.none) {
      return visibleContent;
    }

    final String? audioFile;

    switch (audio) {
      case MatchingColumnAudio.none:
        audioFile = null;
        break;

      case MatchingColumnAudio.word:
        audioFile = _entryFor(match, audioLanguage)?.audio;
        break;

      case MatchingColumnAudio.syllable:
      case MatchingColumnAudio.letter:
        audioFile = syllableAudio[normalizeWordKey(part!)];
        break;
    }

    final normalizedAudio = audioFile?.trim();

    // Якщо аудіо задане конфігурацією, воно має бути доступним.
    if (normalizedAudio == null || normalizedAudio.isEmpty) {
      return null;
    }

    final audioContent = AudioContent.fixed(
      AudioPaths.resolvePronunciation(normalizedAudio),
    );

    // Аудіо без тексту/зображення стає самостійним елементом.
    if (visibleContent == null) {
      return audioContent;
    }

    return _withAudio(visibleContent, audioContent);
  }

  TaskContent _withAudio(TaskContent content, AudioContent audio) {
    return switch (content) {
      TextContent(:final text) => TextContent(text, audio: audio),
      ImageContent(:final imagePath) => ImageContent(imagePath, audio: audio),
      EmojiContent(:final emoji) => EmojiContent(emoji, audio: audio),
      MathContent(:final expression) => MathContent(expression, audio: audio),
      _ => throw ArgumentError(
        'Контент ${content.runtimeType} не підтримує аудіо',
      ),
    };
  }

  /// Ключ видимого вмісту (аудіо до уваги не береться).
  static String _contentKey(TaskContent content) {
    return switch (content) {
      TextContent(:final text) => 't:$text',
      ImageContent(:final imagePath) => 'i:$imagePath',
      EmojiContent(:final emoji) => 'e:$emoji',
      _ => 'o:${content.hashCode}',
    };
  }
}

/// Результат відбору: воронка та готові пари.
class _Selection {
  const _Selection({required this.funnel, required this.pairs});

  final WordFilterResult funnel;
  final List<MatchingPair> pairs;
}
