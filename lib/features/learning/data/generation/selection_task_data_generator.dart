import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/word_picture.dart';
import 'package:school_tasks/features/learning/data/generation/task_data_generator.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_button_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_count_range.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/target_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/word_content/audio_paths.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_entry.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_text.dart';

/// Що показувати в умові чи у варіантах (зараз лише для відношення
/// «той самий концепт»; склади й літери додамо на наступному кроці).
enum SelectionElement { none, image, word }

enum SelectionAudio { none, word }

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
    Random? random,
  }) : _random = random ?? Random() {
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

    if (optionElement == SelectionElement.none &&
        promptElement == SelectionElement.none) {
      throw ArgumentError('Audio-only options need a visible prompt element.');
    }

    // Умова й варіанти одного виду видали б відповідь.
    if (promptElement == optionElement &&
        promptElement != SelectionElement.none &&
        (promptElement == SelectionElement.image ||
            _promptLang == _optionLang)) {
      throw ArgumentError(
        'The prompt and options show the same thing, which gives away the '
        'answer. Use different elements or different languages for words.',
      );
    }

    if (!_range.isSingle) {
      throw ArgumentError(
        'The identity relation needs exactly one correct option.',
      );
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

    if (matches.isEmpty) {
      throw StateError(
        'No words found for the selected configuration. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    // Слова беруться по колу з перемішуванням, щоб не повторювались,
    // доки не вичерпається список.
    final queue = <WordMatch>[];

    return List<SelectionTaskData<TaskContent>>.generate(taskCount, (_) {
      if (queue.isEmpty) {
        queue.addAll([...matches]..shuffle(_random));
      }

      return _createTask(queue.removeLast(), selection);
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
    final options = <String, TaskContent>{};
    final prompts = <String, _Hint>{};
    final usedWordKeys = <String>{};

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

    var funnel = effectiveFilter.apply(bank, language);

    // Слово може бути дистрактором, лише якщо має ресурси варіанта.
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
    required this.candidates,
    required this.options,
    required this.prompts,
  });

  final WordFilterResult funnel;

  /// Слова з ресурсами варіанта (пул дистракторів).
  final List<WordMatch> candidates;

  /// id концепту → варіант відповіді.
  final Map<String, TaskContent> options;

  /// id концепту → умова.
  final Map<String, _Hint> prompts;
}
