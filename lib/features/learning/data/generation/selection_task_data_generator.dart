import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/word_picture.dart';
import 'package:school_tasks/features/learning/data/generation/task_data_generator.dart';
import 'package:school_tasks/features/learning/data/helpers/edit_distance.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_button_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_count_range.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/target_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/word_content/alphabets.dart';
import 'package:school_tasks/features/learning/domain/word_content/audio_paths.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/syllable_search_position.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_entry.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_text.dart';

/// Що показувати в умові чи у варіантах (зараз лише для відношення
/// «той самий концепт»; склади й літери додамо на наступному кроці).
enum SelectionElement { none, image, word, syllable, letter }

enum SelectionAudio { none, word, syllable }

/// Скільки частин слова правильні (лише position = any).
enum SelectionAnswerMode { subset, all }

enum SelectionDistractorMode { random, similar }

enum _Relation { identity, partsOfWord, wordsWithPart }

/// Генератор завдань Selection зі слів банку.
///
/// Умова (зображення, слово, аудіо) і варіанти (зображення, слово, аудіо)
/// відповідають одному концепту: правильний варіант один, решта це
/// дистрактори з інших слів банку. Мови працюють як у Matching:
/// [language] основна, а слово чи аудіо в умові й варіантах може бути
/// іншою мовою.
///
/// Приклад «слово → зображення»:
/// ```dart
/// SelectionTaskDataGenerator(
///   bank: ukWordBank,
///   taskCount: 5,
///   promptElement: SelectionElement.word,
///   promptAudio: SelectionAudio.word,
///   optionElement: SelectionElement.image,
/// )
/// ```
///
/// Приклад «зображення → слово іншою мовою»:
/// `optionElement: SelectionElement.word, optionLanguage: Language.tr`.
class SelectionTaskDataGenerator extends TaskDataGenerator {
  SelectionTaskDataGenerator({
    required this.bank,
    required this.taskCount,
    this.filter = const WordFilter(),
    this.language = Language.uk,
    this.promptElement = SelectionElement.image,
    this.optionElement = SelectionElement.word,
    this.promptAudio = SelectionAudio.none,
    this.optionAudio = SelectionAudio.none,
    this.promptLanguage,
    this.optionLanguage,
    this.promptAudioLanguage,
    this.optionAudioLanguage,
    this.optionCount = 4,
    this.countRange,
    this.distractorPoolSize = 12,
    this.textCase = MatchingTextCase.unchanged,
    this.promptText,
    this.targetFontSize,
    this.targetHeight,
    this.requiresConfirmation = false,
    this.buttonConfig,
    this.printDiagnostics = true,
    this.position = SyllableSearchPosition.any,
    this.answerMode = SelectionAnswerMode.subset,
    this.allowSameWordDistractors = true,
    this.skipRepeatedParts = false,
    Set<String>? targetParts,
    this.distractorMode = SelectionDistractorMode.random,
    Map<String, String> syllableAudio = const {},
    Random? random,
  }) : syllableAudio = Map.unmodifiable({
         for (final e in syllableAudio.entries)
           normalizeWordKey(e.key): e.value,
       }),
       _random = random ?? Random(),
       _targetKeys = targetParts == null
           ? null
           : Set.unmodifiable({
               for (final p in targetParts) normalizeWordKey(p),
             }) {
    _validate();
  }

  final WordBank bank;
  final Random _random;

  final int taskCount;
  final WordFilter filter;

  /// Основна мова (М1).
  final Language language;

  final SelectionElement promptElement;
  final SelectionElement optionElement;
  final SelectionAudio promptAudio;
  final SelectionAudio optionAudio;

  /// Мова слова в умові / у варіантах. null — основна.
  final Language? promptLanguage;
  final Language? optionLanguage;

  /// Мова озвучки умови / варіантів. null — мова відповідного слова.
  final Language? promptAudioLanguage;
  final Language? optionAudioLanguage;

  /// Скільки варіантів показується (коли [countRange] не задано).
  final int optionCount;

  /// Для відношення «той самий концепт» має бути рівно один правильний.
  final SelectionCountRange? countRange;

  /// Скільки дистракторів зберігається в завданні. Решта береться
  /// випадково на кожну спробу.
  final int distractorPoolSize;

  final MatchingTextCase textCase;

  /// Текст умови. null — стандартний залежно від конфігурації.
  final String? promptText;

  final double? targetFontSize;
  final double? targetHeight;

  final bool requiresConfirmation;
  final SelectionButtonConfig? buttonConfig;
  final bool printDiagnostics;

  /// Яка частина слова враховується (будь-яка, перша, остання).
  final SyllableSearchPosition position;

  /// Усі унікальні частини слова чи випадкова підмножина з countRange.
  /// Лише для «частини слова» і position = any.
  final SelectionAnswerMode answerMode;

  /// Для position first/last: власні інші частини слова можуть бути
  /// дистракторами («частини слова»); слова, що містять частину в іншому
  /// місці, можуть бути дистракторами («слова з частиною»).
  /// false — жодних дистракторів з того самого слова.
  final bool allowSameWordDistractors;

  /// Відсіювати слова з повторами частин (ле-ле-ка).
  final bool skipRepeatedParts;

  final SelectionDistractorMode distractorMode;

  /// Склад (нормалізований) → файл озвучки.
  final Map<String, String> syllableAudio;

  /// Частини слова (літери чи склади), які можуть бути ціллю, у
  /// нормалізованому вигляді. null — ціллю може бути будь-яка частина
  /// слів відбору. Лише коли в умові склад чи літера.
  final Set<String>? _targetKeys;

  SelectionCountRange get _range =>
      countRange ??
      SelectionCountRange(
        optionCount: optionCount,
        minCorrect: 1,
        maxCorrect: 1,
      );

  Language get _promptLang => promptLanguage ?? language;

  Language get _optionLang => optionLanguage ?? language;

  Language get _promptAudioLang => promptAudioLanguage ?? _promptLang;

  Language get _optionAudioLang => optionAudioLanguage ?? _optionLang;

  static bool _isPart(SelectionElement e) =>
      e == SelectionElement.syllable || e == SelectionElement.letter;

  bool get _usesLetters =>
      promptElement == SelectionElement.letter ||
      optionElement == SelectionElement.letter;

  _Relation get _relation => _isPart(optionElement)
      ? _Relation.partsOfWord
      : _isPart(promptElement)
      ? _Relation.wordsWithPart
      : _Relation.identity;

  String _key(String text) => normalizeWordKey(text);

  /// Частини слова (склади чи літери) в оригінальному вигляді.
  List<String> _partsOf(WordMatch m) {
    if (_usesLetters) {
      return Alphabets.lettersOf(m.entry.word, language) ?? const [];
    }

    return [
      for (final s in m.entry.syllables)
        if (s.trim().isNotEmpty) s.trim(),
    ];
  }

  /// Унікальні частини: ключ → оригінал (повтори згортаються).
  Map<String, String> _unique(Iterable<String> parts) {
    final result = <String, String>{};
    for (final p in parts) {
      result.putIfAbsent(_key(p), () => p);
    }
    return result;
  }

  /// Правильні частини слова для заданої позиції.
  List<String> _correctParts(List<String> parts) =>
      _unique(position.select(parts)).values.toList();

  bool _hasSyllableAudio(String part) =>
      syllableAudio[_key(part)]?.trim().isNotEmpty ?? false;

  bool _optionAudioOk(String part) =>
      optionAudio != SelectionAudio.syllable || _hasSyllableAudio(part);

  TaskContent _partContent(String part, bool withAudio) {
    final text = textCase.format(part, language);

    if (!withAudio) return TextContent(text);

    final file = syllableAudio[_key(part)]!.trim();

    return TextContent(
      text,
      audio: AudioContent.fixed(AudioPaths.resolvePronunciation(file)),
    );
  }

  /// Діапазон правильних для слова (частини слова).
  SelectionCountRange _partsRange(int uniqueCorrect) {
    final count = _range.optionCount;

    if (position != SyllableSearchPosition.any) {
      return SelectionCountRange(
        optionCount: count,
        minCorrect: 1,
        maxCorrect: 1,
      );
    }

    if (answerMode == SelectionAnswerMode.all) {
      return SelectionCountRange(
        optionCount: count,
        minCorrect: uniqueCorrect,
        maxCorrect: uniqueCorrect,
      );
    }

    return _range;
  }

  /// Пул частин-дистракторів: ключ → оригінал.
  Map<String, String> _createPartPool() {
    final result = <String, String>{};

    if (_usesLetters) {
      for (final letter in Alphabets.of(language)) {
        // Озвучені варіанти: лише літери, для яких є файл озвучки.
        if (optionAudio == SelectionAudio.syllable &&
            !_hasSyllableAudio(letter)) {
          continue;
        }

        result.putIfAbsent(_key(letter), () => letter);
      }
      return result;
    }

    // Якщо варіанти озвучені, дистрактори лише з пулу озвучки.
    if (optionAudio == SelectionAudio.syllable) {
      for (final e in syllableAudio.entries) {
        if (e.key.trim().isNotEmpty && e.value.trim().isNotEmpty) {
          result.putIfAbsent(e.key, () => e.key);
        }
      }
      return result;
    }

    for (final record in bank.records) {
      final entry = record.entry(language);
      if (entry == null) continue;

      for (final s in entry.syllables) {
        if (s.trim().isNotEmpty) result.putIfAbsent(_key(s), () => s.trim());
      }
    }

    return result;
  }

  /// Хибні частини для слова: власні (лише position first/last) і решта.
  ({List<String> own, List<String> others}) _wrongParts(
    List<String> parts,
    Map<String, String> pool,
  ) {
    final all = _unique(parts);
    final correctKeys = {for (final p in _correctParts(parts)) _key(p)};

    final sameWordAllowed =
        position != SyllableSearchPosition.any && allowSameWordDistractors;

    // Без цього всі частини слова виключаються: інакше були б правильними.
    final excluded = sameWordAllowed ? correctKeys : all.keys.toSet();

    final own = <String>[
      if (sameWordAllowed)
        for (final e in all.entries)
          if (!correctKeys.contains(e.key) && _optionAudioOk(e.value)) e.value,
    ];

    final ownKeys = {for (final p in own) _key(p)};

    final others = [
      for (final e in pool.entries)
        if (!excluded.contains(e.key) && !ownKeys.contains(e.key)) e.value,
    ];

    return (own: own, others: others);
  }

  /// Хибні частини за схожістю на правильні (ближчі першими).
  List<String> _rankBySimilarity(
    List<String> correct,
    List<String> candidates,
  ) {
    final scored =
        [
          for (final c in candidates)
            (
              text: c,
              distance: correct
                  .map((x) => editDistance(_key(x), _key(c)))
                  .reduce(min),
              tie: _random.nextInt(1 << 30),
            ),
        ]..sort((a, b) {
          final byDistance = a.distance.compareTo(b.distance);
          return byDistance != 0 ? byDistance : a.tie.compareTo(b.tie);
        });

    return [for (final s in scored) s.text];
  }

  TaskPrompt _buildPrompt(_Hint hint, String text) {
    final visible = hint.visible;

    return TaskPrompt(
      content: [TextContent(text), if (visible == null) hint.audio!],
      target: visible == null
          ? null
          : TargetContent(
              target: visible,
              fontSize: targetFontSize,
              height: targetHeight,
            ),
    );
  }

  void _validate() {
    if (taskCount < 1) {
      throw ArgumentError.value(taskCount, 'taskCount', 'Must be at least 1.');
    }

    if (promptElement == SelectionElement.none &&
        promptAudio == SelectionAudio.none) {
      throw ArgumentError('The prompt must have a visible element or audio.');
    }

    if (optionElement == SelectionElement.none &&
        optionAudio == SelectionAudio.none) {
      throw ArgumentError('Options must have a visible element or audio.');
    }

    if (_isPart(promptElement) && _isPart(optionElement)) {
      throw ArgumentError(
        'Syllables or letters can be in the prompt or in the options, '
        'not in both.',
      );
    }

    // Озвучка складів працює і для літер: файли беруться з одного словника.
    if (promptAudio == SelectionAudio.syllable && !_isPart(promptElement)) {
      throw ArgumentError(
        'Prompt syllable audio needs a syllable or letter prompt.',
      );
    }

    if (optionAudio == SelectionAudio.syllable && !_isPart(optionElement)) {
      throw ArgumentError(
        'Option syllable audio needs syllable or letter options.',
      );
    }

    switch (_relation) {
      case _Relation.identity:
        if (optionElement == SelectionElement.none &&
            promptElement == SelectionElement.none) {
          throw ArgumentError('Audio-only options need a visible prompt.');
        }

        if (promptElement == optionElement &&
            promptElement != SelectionElement.none &&
            (promptElement == SelectionElement.image ||
                _promptLang == _optionLang)) {
          throw ArgumentError(
            'The prompt and options show the same thing, which gives away '
            'the answer.',
          );
        }

        if (!_range.isSingle) {
          throw ArgumentError(
            'The identity relation needs one correct option.',
          );
        }

      case _Relation.partsOfWord:
        if (optionAudio == SelectionAudio.word) {
          throw ArgumentError('Syllable or letter options have no word audio.');
        }

        // У довгому слові «всередині» може бути кілька правильних частин.
        if (position == SyllableSearchPosition.middle) {
          throw ArgumentError(
            'Position middle works only when the prompt is a syllable '
            'or letter, not for options.',
          );
        }

      case _Relation.wordsWithPart:
        if (promptAudio == SelectionAudio.word) {
          throw ArgumentError('A syllable or letter prompt has no word audio.');
        }
    }

    final targets = _targetKeys;

    if (targets != null) {
      if (_relation != _Relation.wordsWithPart) {
        throw ArgumentError(
          'targetParts works only when the prompt is a syllable or letter.',
        );
      }

      if (targets.isEmpty) {
        throw ArgumentError('targetParts must not be empty.');
      }
    }

    if (distractorPoolSize < _range.optionCount - 1) {
      throw ArgumentError.value(
        distractorPoolSize,
        'distractorPoolSize',
        'Must be at least optionCount - 1.',
      );
    }
  }

  @override
  List<TaskData> generate() {
    final selection = _select();
    final matches = selection.funnel.matches;

    if (kDebugMode && printDiagnostics) {
      final rules = selection.funnel.rulesReport;
      debugPrint(
        'Selection: ${selection.funnel.funnel}'
        '${rules.isEmpty ? '' : '\n$rules'}',
      );
    }

    if (selection.missingTargets.isNotEmpty) {
      throw StateError(
        'Unusable targetParts: ${selection.missingTargets.join('; ')}. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    if (matches.isEmpty) {
      throw StateError(
        'No words found for the selected configuration. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    // Слова беруться по колу з перемішуванням, щоб не повторювались,
    // доки не вичерпається список.
    final relation = _relation;
    final queue = <Object>[];

    return List<SelectionTaskData<TaskContent>>.generate(taskCount, (_) {
      if (queue.isEmpty) {
        queue
          ..addAll(
            relation == _Relation.wordsWithPart
                ? selection.targets.values
                : matches,
          )
          ..shuffle(_random);
      }

      final item = queue.removeLast();

      return switch (relation) {
        _Relation.identity => _createTask(item as WordMatch, selection),
        _Relation.partsOfWord => _createPartsTask(item as WordMatch, selection),
        _Relation.wordsWithPart => _createWithPartTask(
          item as _PartTarget,
          selection,
        ),
      };
    });
  }

  /// Воронка відбору без генерації завдань і без винятків.
  WordFilterResult diagnose() => _select().funnel;

  SelectionTaskData<TaskContent> _createTask(
    WordMatch match,
    _Selection selection,
  ) {
    final range = _range;
    final correct = selection.options[match.record.id]!;
    final mainKey = normalizeWordKey(match.entry.word);

    // Дистрактори: інші слова з унікальним вмістом. Слова з тим самим
    // написанням (омоніми) виключаються: вони теж були б правильними.
    final seen = <String>{_contentKey(correct)};
    final pool = <TaskContent>[];

    for (final candidate in [...selection.candidates]..shuffle(_random)) {
      if (pool.length >= distractorPoolSize) break;

      if (candidate.record.id == match.record.id ||
          normalizeWordKey(candidate.entry.word) == mainKey) {
        continue;
      }

      final option = selection.options[candidate.record.id]!;
      if (seen.add(_contentKey(option))) pool.add(option);
    }

    if (pool.length < range.optionCount - 1) {
      throw StateError(
        'Not enough distractors for "${match.record.id}": '
        'need ${range.optionCount - 1}, found ${pool.length}.',
      );
    }

    final hint = selection.prompts[match.record.id]!;
    final visible = hint.visible;

    return SelectionTaskData<TaskContent>(
      prompt: TaskPrompt(
        content: [
          TextContent(promptText ?? _defaultPromptText()),
          if (visible == null) hint.audio!,
        ],
        target: visible == null
            ? null
            : TargetContent(
                target: visible,
                fontSize: targetFontSize,
                height: targetHeight,
              ),
      ),
      correctAnswers: [correct],
      wrongAnswers: List.unmodifiable(pool),
      countRange: range,
      requiresConfirmation: requiresConfirmation,
      buttonConfig: buttonConfig,
    );
  }

  String _defaultPromptText() {
    if (promptElement == SelectionElement.none) {
      return 'Послухай і знайди правильну відповідь';
    }

    if (promptElement == SelectionElement.image &&
        optionElement == SelectionElement.word) {
      return 'Яке слово відповідає зображенню?';
    }

    if (promptElement == SelectionElement.word &&
        optionElement == SelectionElement.image) {
      return 'Яке зображення відповідає слову?';
    }

    if (promptElement == SelectionElement.word &&
        optionElement == SelectionElement.word) {
      return 'Знайди відповідне слово';
    }

    return 'Знайди правильну відповідь';
  }

  // ---------------------------------------------------------------------
  // Відбір слів
  // ---------------------------------------------------------------------

  _Selection _select() {
    var effectiveFilter = filter;

    // Слова без потрібного перекладу відсіюються.
    final extraLanguages = <Language>{
      if (promptElement == SelectionElement.word) _promptLang,
      if (promptAudio == SelectionAudio.word) _promptAudioLang,
      if (optionElement == SelectionElement.word) _optionLang,
      if (optionAudio == SelectionAudio.word) _optionAudioLang,
    }..remove(language);

    if (extraLanguages.isNotEmpty) {
      effectiveFilter = effectiveFilter.copyWith(
        requiredLanguages: {
          ...effectiveFilter.requiredLanguages,
          ...extraLanguages,
        },
      );
    }

    // Для літер слова мають складатися лише з літер абетки.
    if (_usesLetters) {
      effectiveFilter = effectiveFilter.copyWith(onlyAlphabetLetters: true);
    }

    final start = effectiveFilter.apply(bank, language);

    return switch (_relation) {
      _Relation.identity => _selectIdentity(start),
      _Relation.partsOfWord => _selectPartsOfWord(start),
      _Relation.wordsWithPart => _selectWordsWithPart(start),
    };
  }

  _Selection _selectIdentity(WordFilterResult start) {
    // Слово може бути дистрактором, лише якщо має ресурси варіанта.
    var funnel = start;
    final options = <String, TaskContent>{};
    final prompts = <String, _Hint>{};
    final usedWordKeys = <String>{};

    funnel = funnel.refine('ресурси варіантів', (m) {
      final option = _createOption(m);
      if (option == null) return false;

      options[m.record.id] = option;
      return true;
    });

    final candidates = List<WordMatch>.unmodifiable(funnel.matches);

    // Цілями стають лише слова з ресурсами умови.
    funnel = funnel.refine('ресурси умови', (m) {
      final hint = _createHint(m);
      if (hint == null) return false;

      prompts[m.record.id] = hint;
      return true;
    });

    // Однакове слово в двох мовах (radar / radar) видало б відповідь.
    if (promptElement == SelectionElement.word &&
        optionElement == SelectionElement.word) {
      funnel = funnel.refine('збіг умови й варіанта', (m) {
        final a = _entryFor(m, _promptLang)?.word ?? '';
        final b = _entryFor(m, _optionLang)?.word ?? '';
        return normalizeWordKey(a) != normalizeWordKey(b);
      });
    }

    // Різних варіантів має вистачати на одне завдання.
    final distinctOptions = {
      for (final c in candidates) _contentKey(options[c.record.id]!),
    }.length;

    funnel = funnel.refine(
      'достатньо варіантів',
      (_) => distinctOptions >= _range.optionCount,
    );

    // Однакові слова (омоніми різних концептів) не стають ціллю двічі.
    funnel = funnel.refine('унікальність слова', (m) {
      final key = normalizeWordKey(m.entry.word);
      return key.isNotEmpty && usedWordKeys.add(key);
    });

    return _Selection(
      funnel: funnel,
      candidates: candidates,
      options: options,
      prompts: prompts,
    );
  }

  // ---------------------------------------------------------------------
  // Контент
  // ---------------------------------------------------------------------

  /// Слово потрібною мовою: основну беремо з відбору, іншу з запису.
  WordEntry? _entryFor(WordMatch match, Language lang) =>
      lang == language ? match.entry : match.record.entry(lang);

  /// null — аудіо не потрібне або [needed] false; [missing] true, якщо
  /// аудіо потрібне, але файлу немає.
  ({AudioContent? audio, bool missing}) _wordAudio(
    WordMatch match,
    SelectionAudio kind,
    Language lang,
  ) {
    if (kind == SelectionAudio.none) return (audio: null, missing: false);

    final file = _entryFor(match, lang)?.audio?.trim();

    if (file == null || file.isEmpty) return (audio: null, missing: true);

    return (
      audio: AudioContent.fixed(AudioPaths.resolvePronunciation(file)),
      missing: false,
    );
  }

  /// Видимий елемент: зображення чи слово, з прикріпленим аудіо.
  /// null — немає потрібного ресурсу.
  TaskContent? _visual(
    WordMatch match,
    SelectionElement element,
    Language lang,
    AudioContent? audio,
  ) {
    switch (element) {
      case SelectionElement.none:
        return null;

      case SelectionElement.image:
        return createPictureContent(
          match.concept,
          audio: audio,
          source: filter.pictureSource,
        );

      case SelectionElement.word:
        final entry = _entryFor(match, lang);
        if (entry == null) return null;

        return TextContent(textCase.format(entry.word, lang), audio: audio);
      case SelectionElement.syllable:
      case SelectionElement.letter:
        // Склади й літери будуються окремо (_partContent), сюди не потрапляють.
        return null;
    }
  }

  TaskContent? _createOption(WordMatch match) {
    final audio = _wordAudio(match, optionAudio, _optionAudioLang);
    if (audio.missing) return null;

    if (optionElement == SelectionElement.none) return audio.audio;

    return _visual(match, optionElement, _optionLang, audio.audio);
  }

  _Hint? _createHint(WordMatch match) {
    final audio = _wordAudio(match, promptAudio, _promptAudioLang);
    if (audio.missing) return null;

    if (promptElement == SelectionElement.none) {
      return _Hint(audio: audio.audio);
    }

    final visible = _visual(match, promptElement, _promptLang, audio.audio);
    if (visible == null) return null;

    return _Hint(visible: visible);
  }

  /// Ключ вмісту варіанта (аудіо прикріпленого до тексту чи зображення
  /// до уваги не береться).
  static String _contentKey(TaskContent content) {
    return switch (content) {
      TextContent(:final text) => 't:$text',
      ImageContent(:final imagePath) => 'i:$imagePath',
      EmojiContent(:final emoji) => 'e:$emoji',
      AudioContent(:final audioPath) => 'a:$audioPath',
      _ => 'o:${content.hashCode}',
    };
  }

  _Selection _selectWordsWithPart(WordFilterResult start) {
    final options = <String, TaskContent>{};
    final partsById = <String, List<String>>{};

    var funnel = start;

    funnel = funnel.refine('ресурси варіантів', (m) {
      final option = _createOption(m);
      if (option == null) return false;

      options[m.record.id] = option;
      return true;
    });

    funnel = funnel.refine('частини слова', (m) {
      final parts = _partsOf(m);
      if (parts.isEmpty) return false;

      partsById[m.record.id] = parts;
      return true;
    });

    if (skipRepeatedParts) {
      funnel = funnel.refine('без повторів частин', (m) {
        final parts = partsById[m.record.id]!;
        return _unique(parts).length == parts.length;
      });
    }

    final candidates = List<WordMatch>.unmodifiable(funnel.matches);

    // Усі частини слова та ті, що відповідають позиції.
    final allKeys = <String, String>{};
    final containsKeys = <String, Set<String>>{};
    final relationKeys = <String, Set<String>>{};

    for (final m in candidates) {
      final id = m.record.id;
      final parts = partsById[id]!;

      for (final p in parts) {
        allKeys.putIfAbsent(_key(p), () => p);
      }

      containsKeys[id] = {for (final p in parts) _key(p)};
      relationKeys[id] = {for (final p in position.select(parts)) _key(p)};
    }

    final range = _range;
    final sameWordAllowed =
        position != SyllableSearchPosition.any && allowSameWordDistractors;
    final targets = <String, _PartTarget>{};

    for (final entry in allKeys.entries) {
      // Явно задані цілі: решта частин не розглядається.
      if (_targetKeys != null && !_targetKeys.contains(entry.key)) continue;
      if (promptAudio == SelectionAudio.syllable &&
          !_hasSyllableAudio(entry.value)) {
        continue;
      }

      final correct = <TaskContent>[];
      final correctSeen = <String>{};

      for (final m in candidates) {
        final id = m.record.id;
        if (!relationKeys[id]!.contains(entry.key)) continue;

        final option = options[id]!;
        if (correctSeen.add(_contentKey(option))) correct.add(option);
      }

      final wrong = <TaskContent>[];
      final wrongSeen = <String>{};

      for (final m in candidates) {
        final id = m.record.id;

        if (relationKeys[id]!.contains(entry.key)) continue;
        if (!sameWordAllowed && containsKeys[id]!.contains(entry.key)) continue;

        final option = options[id]!;
        final key = _contentKey(option);

        // Однаковий вміст у правильних і хибних робить відповідь неоднозначною.
        if (correctSeen.contains(key)) continue;
        if (wrongSeen.add(key)) wrong.add(option);
      }

      final c = min(correct.length, distractorPoolSize);
      final w = min(wrong.length, distractorPoolSize);
      final lowest = max(range.minCorrect, range.optionCount - w);
      final highest = min(range.maxCorrect, c);

      if (lowest > highest) continue;

      targets[entry.key] = _PartTarget(entry.value, correct, wrong);
    }

    // Явно названа ціль, яку не вдалося використати, — помилка конфігурації.
    final missing = <String>[];

    for (final key in _targetKeys ?? const <String>{}) {
      if (targets.containsKey(key)) continue;

      final raw = allKeys[key];

      missing.add(
        raw == null
            ? '"$key": no word contains it'
            : (promptAudio == SelectionAudio.syllable &&
                  !_hasSyllableAudio(raw))
            ? '"$key": no audio in syllableAudio'
            : '"$key": not enough correct or wrong options',
      );
    }

    funnel = funnel.refine(
      'слова цілей',
      (m) => targets.keys.any(relationKeys[m.record.id]!.contains),
    );

    return _Selection(
      funnel: funnel,
      candidates: candidates,
      options: options,
      partsById: partsById,
      targets: targets,
      missingTargets: missing,
    );
  }

  SelectionTaskData<TaskContent> _createWithPartTask(
    _PartTarget target,
    _Selection selection,
  ) {
    final range = _range;
    final correct = [...target.correct]..shuffle(_random);
    final wrong = [...target.wrong]..shuffle(_random);

    return SelectionTaskData<TaskContent>(
      prompt: TaskPrompt(
        content: [TextContent(promptText ?? _withPartPromptText(range))],
        target: TargetContent(
          target: _partContent(
            target.raw,
            promptAudio == SelectionAudio.syllable,
          ),
          fontSize: targetFontSize ?? 64,
          height: targetHeight,
        ),
      ),
      correctAnswers: correct.take(distractorPoolSize).toList(),
      wrongAnswers: wrong.take(distractorPoolSize).toList(),
      countRange: range,
      requiresConfirmation: requiresConfirmation,
      buttonConfig: buttonConfig,
    );
  }

  String _withPartPromptText(SelectionCountRange range) {
    final letters = _usesLetters;
    final isImage = optionElement == SelectionElement.image;
    final withPart = letters ? 'цією літерою' : 'цим складом';

    final place = switch (position) {
      SyllableSearchPosition.any => '',
      SyllableSearchPosition.first => ' на початку',
      SyllableSearchPosition.last => ' в кінці',
      SyllableSearchPosition.middle => ' всередині слова',
    };

    if (range.isSingle) {
      return 'Знайди ${isImage ? 'зображення' : 'слово'} з $withPart$place';
    }

    return 'Знайди всі ${isImage ? 'зображення' : 'слова'} з $withPart$place.'
        '${range.allowsEmpty ? ' Їх може не бути.' : ''}';
  }

  _Selection _selectPartsOfWord(WordFilterResult start) {
    final partsById = <String, List<String>>{};
    final prompts = <String, _Hint>{};
    final usedWordKeys = <String>{};
    final pool = _createPartPool();

    var funnel = start;

    funnel = funnel.refine('частини слова', (m) {
      final parts = _partsOf(m);
      if (parts.isEmpty) return false;

      partsById[m.record.id] = parts;
      return true;
    });

    if (skipRepeatedParts) {
      funnel = funnel.refine('без повторів частин', (m) {
        final parts = partsById[m.record.id]!;
        return _unique(parts).length == parts.length;
      });
    }

    if (optionAudio == SelectionAudio.syllable) {
      funnel = funnel.refine(
        'аудіо частин',
        (m) => _correctParts(partsById[m.record.id]!).every(_hasSyllableAudio),
      );
    }

    funnel = funnel.refine('кількість правильних', (m) {
      if (position != SyllableSearchPosition.any) return true;

      final n = _correctParts(partsById[m.record.id]!).length;

      return answerMode == SelectionAnswerMode.all
          ? n <= _range.optionCount
          : n >= _range.minCorrect;
    });

    funnel = funnel.refine('дистрактори', (m) {
      final parts = partsById[m.record.id]!;
      final n = _correctParts(parts).length;
      final range = _partsRange(n);
      final wrong = _wrongParts(parts, pool);
      final available = wrong.own.length + wrong.others.length;

      return min(available, distractorPoolSize) >=
          range.optionCount - min(range.maxCorrect, n);
    });

    funnel = funnel.refine('ресурси умови', (m) {
      final hint = _createHint(m);
      if (hint == null) return false;

      prompts[m.record.id] = hint;
      return true;
    });

    funnel = funnel.refine('унікальність слова', (m) {
      final key = normalizeWordKey(m.entry.word);
      return key.isNotEmpty && usedWordKeys.add(key);
    });

    return _Selection(
      funnel: funnel,
      prompts: prompts,
      partsById: partsById,
      partPool: pool,
    );
  }

  SelectionTaskData<TaskContent> _createPartsTask(
    WordMatch match,
    _Selection selection,
  ) {
    final parts = selection.partsById[match.record.id]!;
    final correct = _correctParts(parts);
    final range = _partsRange(correct.length);
    final withAudio = optionAudio == SelectionAudio.syllable;

    final wrong = _wrongParts(parts, selection.partPool);

    final others = distractorMode == SelectionDistractorMode.similar
        ? _rankBySimilarity(correct, wrong.others)
        : ([...wrong.others]..shuffle(_random));

    return SelectionTaskData<TaskContent>(
      prompt: _buildPrompt(
        selection.prompts[match.record.id]!,
        promptText ?? _partsPromptText(range),
      ),
      correctAnswers: [for (final p in correct) _partContent(p, withAudio)],
      wrongAnswers: [
        for (final p in [...wrong.own, ...others].take(distractorPoolSize))
          _partContent(p, withAudio),
      ],
      countRange: range,
      requiresConfirmation: requiresConfirmation,
      buttonConfig: buttonConfig,
    );
  }

  String _partsPromptText(SelectionCountRange range) {
    final letters = _usesLetters;
    final one = letters ? 'літеру' : 'склад';
    final many = letters ? 'літери' : 'склади';

    if (position == SyllableSearchPosition.first) {
      return letters ? 'Яка літера перша?' : 'Який склад перший?';
    }

    if (position == SyllableSearchPosition.last) {
      return letters ? 'Яка літера остання?' : 'Який склад останній?';
    }

    if (range.isSingle) return 'Вибери $one із цього слова';

    if (answerMode == SelectionAnswerMode.all) {
      return 'Вибери всі $many цього слова';
    }

    return 'Вибери всі $many з цього слова.'
        '${range.allowsEmpty ? ' Їх може не бути.' : ''}';
  }
}

/// Частина-ціль з пулами правильних і хибних варіантів.
class _PartTarget {
  const _PartTarget(this.raw, this.correct, this.wrong);

  final String raw;
  final List<TaskContent> correct;
  final List<TaskContent> wrong;
}

/// Умова: видимий елемент (з аудіо чи без) або лише аудіо.
class _Hint {
  const _Hint({this.visible, this.audio});

  final TaskContent? visible;
  final AudioContent? audio;
}

class _Selection {
  const _Selection({
    required this.funnel,
    this.candidates = const [],
    this.options = const {},
    this.prompts = const {},
    this.partsById = const {},
    this.partPool = const {},
    this.targets = const {},
    this.missingTargets = const [],
  });

  final WordFilterResult funnel;

  /// Слова з ресурсами варіанта.
  final List<WordMatch> candidates;

  /// id концепту → варіант відповіді.
  final Map<String, TaskContent> options;

  /// id концепту → умова.
  final Map<String, _Hint> prompts;

  /// id концепту → частини слова.
  final Map<String, List<String>> partsById;

  /// Пул частин-дистракторів (ключ → оригінал).
  final Map<String, String> partPool;

  /// Ключ частини → ціль («слова з частиною»).
  final Map<String, _PartTarget> targets;

  /// Явно задані цілі, які не вдалося використати (з причиною).
  final List<String> missingTargets;
}
