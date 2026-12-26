import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_column_element.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/matching_text_case.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/word_picture.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/memory_pair.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/word_content/audio_paths.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_entry.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_text.dart';

import '../../../domain/word_content/syllable_search_position.dart';
import 'word_parts.dart';

/// На якій картці розташоване аудіо.
enum MemoryAudioPlace {
  /// Без аудіо.
  none,

  /// Картка B (прихований вміст).
  hidden,

  /// Картка A, лицьова сторона.
  faceFront,

  /// Картка A, зворотний бік.
  faceBack,
}

/// Що озвучується.
enum MemoryAudioSource {
  /// Без аудіо.
  none,

  /// Слово (мовою [MemoryPairBuilder.audioLanguage]).
  word,

  /// Склад основної мови (той самий, що показується на картках).
  syllable,

  /// Літера основної мови.
  letter,
}

/// Не більше [max] випадкових елементів; null — усі.
@visibleForTesting
List<T> limitRandom<T>(List<T> items, int? max, Random random) {
  if (max == null || max >= items.length) return List.unmodifiable(items);

  final shuffled = [...items]..shuffle(random);
  return List.unmodifiable(shuffled.take(max));
}

/// Формує пул пар [MemoryPair] зі слів банку.
///
/// Тонкий шар поверх `WordBank` і `WordFilter`: результат `build()`
/// підставляється в `MemoryTaskData.pairPool`. Вибір конкретних пар для
/// дошки далі робить `TopicAttemptGenerator`.
///
/// Елементи карток задаються як у Matching ([MatchingColumnElement]):
/// зображення (або емодзі), слово, склад чи нічого. Аудіо прикріплюється
/// до однієї картки ([audioPlace]), щоб не виникало неоднозначності.
///
/// Мови. [language] це основна мова (М1): за нею працюють маска слова й
/// складу, склади, озвучка складів. Слово на картці та аудіо слова можуть
/// бути іншою мовою (М2): [hiddenLanguage], [faceFrontLanguage],
/// [faceBackLanguage], [audioLanguage]. Якщо не вказано, береться
/// [language]. Потрібні мови додаються у фільтр автоматично, слова без
/// перекладу відсіюються. Склади завжди основної мови.
///
/// Приклад «слово М1 + слово М2 + картинка + аудіо М2»:
/// ```dart
/// MemoryPairBuilder(
///   bank: bank,
///   maxPairs: 6
///   language: Language.uk,
///   hiddenElement: MatchingColumnElement.image,
///   faceFrontElement: MatchingColumnElement.word,
///   faceBackElement: MatchingColumnElement.word,
///   faceBackLanguage: Language.tr,
///   audioLanguage: Language.tr,
/// ).build();
/// ```
class MemoryPairBuilder {
  MemoryPairBuilder({
    required this.bank,
    this.maxPairs,
    this.filter = const WordFilter(),
    this.language = Language.uk,
    this.hiddenElement = MatchingColumnElement.image,
    this.faceFrontElement = MatchingColumnElement.word,
    this.faceBackElement = MatchingColumnElement.image,
    this.hiddenLanguage,
    this.faceFrontLanguage,
    this.faceBackLanguage,
    this.audioPlace = MemoryAudioPlace.hidden,
    this.audioSource = MemoryAudioSource.word,
    this.audioLanguage,
    this.textCase = MatchingTextCase.unchanged,
    this.matchAudioSource = MemoryAudioSource.none,
    this.matchAudioLanguage,
    this.partPosition = SyllableSearchPosition.any,
    Map<String, String> syllableAudio = const {},
    this.printDiagnostics = true,
    Random? random,
  }) : syllableAudio = Map.unmodifiable({
         for (final entry in syllableAudio.entries)
           normalizeWordKey(entry.key): entry.value,
       }),
       _random = random ?? Random() {
    final limit = maxPairs;
    if (limit != null && limit < 1) {
      throw ArgumentError.value(limit, 'maxPairs', 'Must be at least 1.');
    }

    _validateCard('hidden', hiddenElement, MemoryAudioPlace.hidden);
    _validateCard('faceFront', faceFrontElement, MemoryAudioPlace.faceFront);
    _validateLanguages();
    _validateParts();
  }

  final WordBank bank;
  final Random _random;

  /// Найбільша кількість пар у пулі; null — усі відібрані. Якщо відібраних
  /// більше, береться випадкова підмножина. Для скінченної дошки пул має
  /// бути не меншим за `gridSize.pairCount`.
  final int? maxPairs;

  /// Фільтр слів (теги, довжини, маска складу, візуал тощо).
  final WordFilter filter;

  /// Основна мова (М1).
  final Language language;

  /// Картка B: прихований вміст.
  final MatchingColumnElement hiddenElement;

  /// Картка A: лицьова сторона.
  final MatchingColumnElement faceFrontElement;

  /// Картка A: зворотний бік. `none` — картка A не перевертається.
  final MatchingColumnElement faceBackElement;

  /// Мова слова на картці B. null — основна.
  final Language? hiddenLanguage;

  /// Мова слова на лицьовій стороні картки A. null — основна.
  final Language? faceFrontLanguage;

  /// Мова слова на зворотному боці картки A. null — основна.
  final Language? faceBackLanguage;

  final MemoryAudioPlace audioPlace;
  final MemoryAudioSource audioSource;

  /// Мова озвучки слова. null — основна. Для озвучки складів не
  /// використовується (склади лише основної мови).
  final Language? audioLanguage;

  final MatchingTextCase textCase;

  /// Що озвучується при збігу. `none` — окремого аудіо немає.
  final MemoryAudioSource matchAudioSource;

  /// Мова озвучки слова при збігу. null — основна.
  final Language? matchAudioLanguage;

  Language get _matchAudioLang => matchAudioLanguage ?? language;

  /// Склад основної мови (нормалізований) → файл озвучки. Потрібна для
  /// [MemoryAudioSource.syllable].
  final Map<String, String> syllableAudio;

  /// Друкувати воронку відбору в консоль (лише в debug).
  final bool printDiagnostics;

  Language get _hiddenLang => hiddenLanguage ?? language;

  Language get _faceFrontLang => faceFrontLanguage ?? language;

  Language get _faceBackLang => faceBackLanguage ?? language;

  Language get _audioLang => audioLanguage ?? language;

  bool get _hasAudio =>
      audioPlace != MemoryAudioPlace.none &&
      audioSource != MemoryAudioSource.none;

  /// Які склади чи літери слова можуть потрапити на картку.
  final SyllableSearchPosition partPosition;

  static bool _isPartElement(MatchingColumnElement element) =>
      element == MatchingColumnElement.syllable ||
      element == MatchingColumnElement.letter;

  bool _uses(MatchingColumnElement element, MemoryAudioSource source) =>
      hiddenElement == element ||
      faceFrontElement == element ||
      faceBackElement == element ||
      (_hasAudio && audioSource == source) ||
      matchAudioSource == source;

  bool get _usesLetters =>
      _uses(MatchingColumnElement.letter, MemoryAudioSource.letter);

  bool get _usesSyllables =>
      _uses(MatchingColumnElement.syllable, MemoryAudioSource.syllable);

  WordPartKind? get _partKind => _usesLetters
      ? WordPartKind.letter
      : _usesSyllables
      ? WordPartKind.syllable
      : null;

  static bool _isPartSource(MemoryAudioSource source) =>
      source == MemoryAudioSource.syllable ||
      source == MemoryAudioSource.letter;

  bool get _isPartAudio => _isPartSource(audioSource);

  /// Чи впізнають пару саме за складом або літерою.
  bool get _partIdentifiesPair {
    if (_isPartElement(hiddenElement) ||
        _isPartElement(faceFrontElement) ||
        _isPartElement(faceBackElement)) {
      return true;
    }

    if (!_hasAudio || !_isPartAudio) return false;

    // Картка лише з аудіо частини слова.
    final element = switch (audioPlace) {
      MemoryAudioPlace.hidden => hiddenElement,
      MemoryAudioPlace.faceFront => faceFrontElement,
      MemoryAudioPlace.faceBack => faceBackElement,
      MemoryAudioPlace.none => null,
    };

    return element == MatchingColumnElement.none;
  }

  void _validateParts() {
    if (_usesLetters && _usesSyllables) {
      throw ArgumentError('Syllables and letters cannot be mixed.');
    }

    if (_partKind == null && partPosition != SyllableSearchPosition.any) {
      throw ArgumentError('partPosition needs syllables or letters.');
    }
  }

  /// Мови, крім основної, які потрібні для слів на картках і в аудіо.
  Set<Language> get _extraLanguages => {
    if (hiddenElement == MatchingColumnElement.word) _hiddenLang,
    if (faceFrontElement == MatchingColumnElement.word) _faceFrontLang,
    if (faceBackElement == MatchingColumnElement.word) _faceBackLang,
    if (_hasAudio && audioSource == MemoryAudioSource.word) _audioLang,
    if (matchAudioSource == MemoryAudioSource.word) _matchAudioLang,
  }..remove(language);

  void _validateCard(
    String name,
    MatchingColumnElement element,
    MemoryAudioPlace place,
  ) {
    final hasAudioHere = _hasAudio && audioPlace == place;

    if (element == MatchingColumnElement.none && !hasAudioHere) {
      throw ArgumentError('$name must have a visible element or audio.');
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

    check('hiddenLanguage', _isPartElement(hiddenElement), hiddenLanguage);
    check(
      'faceFrontLanguage',
      _isPartElement(faceFrontElement),
      faceFrontLanguage,
    );
    check(
      'faceBackLanguage',
      _isPartElement(faceBackElement),
      faceBackLanguage,
    );
    check('audioLanguage', _hasAudio && _isPartAudio, audioLanguage);
    check(
      'matchAudioLanguage',
      _isPartSource(matchAudioSource),
      matchAudioLanguage,
    );
  }

  /// Будує пул пар. Кидає [StateError], якщо не відібрано жодної.
  List<MemoryPair> build() {
    final selection = _select();

    if (kDebugMode && printDiagnostics) {
      final rules = selection.funnel.rulesReport;
      debugPrint(
        'MemoryPairs: ${selection.funnel.funnel} '
        '(макс. пар: ${maxPairs ?? 'усі'})'
        '${rules.isEmpty ? '' : '\n$rules'}',
      );
    }

    if (selection.pairs.isEmpty) {
      throw StateError(
        'No suitable words to build memory pairs. '
        'Funnel: ${selection.funnel.funnel}.',
      );
    }

    return limitRandom(selection.pairs, maxPairs, _random);
  }

  /// Воронка відбору без побудови пулу і без винятків.
  WordFilterResult diagnose() => _select().funnel;

  // ---------------------------------------------------------------------
  // Відбір слів і побудова пар
  // ---------------------------------------------------------------------

  _Selection _select() {
    final pairsById = <String, MemoryPair>{};
    final usedKeys = <String>{};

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

    // Для озвучки складу обираємо лише серед складів, що мають озвучку.
    final needsSyllableAudio =
        (_hasAudio && audioSource == MemoryAudioSource.syllable) ||
        matchAudioSource == MemoryAudioSource.syllable;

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
        (_hasAudio && _isPartAudio) || _isPartSource(matchAudioSource);

    // Картки з потрібних ресурсів: зображення, слова, аудіо тощо.
    funnel = funnel.refine('ресурси карток', (m) {
      // Та сама частина слова на всіх картках пари і в аудіо.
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

      final audio = _hasAudio
          ? _createAudio(m, part, audioSource, _audioLang)
          : null;
      if (_hasAudio && audio == null) return false;

      final matchAudio = _createAudio(
        m,
        part,
        matchAudioSource,
        _matchAudioLang,
      );
      if (matchAudioSource != MemoryAudioSource.none && matchAudio == null) {
        return false;
      }

      final hidden = _createCard(
        m,
        part,
        hiddenElement,
        _hiddenLang,
        _audioFor(MemoryAudioPlace.hidden, audio),
      );
      final front = _createCard(
        m,
        part,
        faceFrontElement,
        _faceFrontLang,
        _audioFor(MemoryAudioPlace.faceFront, audio),
      );

      if (hidden == null || front == null) return false;

      TaskContent? back;
      final backWanted =
          faceBackElement != MatchingColumnElement.none ||
          (_hasAudio && audioPlace == MemoryAudioPlace.faceBack);

      if (backWanted) {
        back = _createCard(
          m,
          part,
          faceBackElement,
          _faceBackLang,
          _audioFor(MemoryAudioPlace.faceBack, audio),
        );
        if (back == null) return false;
      }

      final identifies = part != null && _partIdentifiesPair;

      pairsById[m.record.id] = MemoryPair(
        id: m.record.id,
        hiddenContent: hidden,
        faceFront: front,
        faceBack: back,
        partKey: identifies ? normalizeWordKey(part) : null,
        fittingKeys: identifies ? fittingKeys : const {},
        matchAudio: matchAudio,
      );
      return true;
    });

    // Лицьова сторона A не має збігатися з B чи зворотним боком A
    // (наприклад, однакове слово в двох мовах: radar / radar).
    // Збіг B і зворотного боку A допустимий (картинка).
    funnel = funnel.refine('збіг карток пари', (m) {
      final pair = pairsById[m.record.id]!;
      final frontKey = _contentKey(pair.faceFront);

      if (frontKey == _contentKey(pair.hiddenContent)) return false;

      final back = pair.faceBack;
      if (back != null && frontKey == _contentKey(back)) return false;

      return true;
    });

    // Видимий вміст карток не повторюється між парами: однакові картки
    // (однакове слово, склад, зображення чи емодзі) плутають гравця.
    funnel = funnel.refine('унікальність карток', (m) {
      final pair = pairsById[m.record.id]!;

      // Склади й літери можуть повторюватись у пулі: їх розводить
      // MemoryBoardPicker під час складання дошки.
      final keys = {
        if (!_isPartElement(hiddenElement)) _contentKey(pair.hiddenContent),
        if (!_isPartElement(faceFrontElement)) _contentKey(pair.faceFront),
        if (pair.faceBack != null && !_isPartElement(faceBackElement))
          _contentKey(pair.faceBack!),
      };

      if (keys.any(usedKeys.contains)) return false;

      usedKeys.addAll(keys);
      return true;
    });

    return _Selection(
      funnel: funnel,
      pairs: [for (final m in funnel.matches) pairsById[m.record.id]!],
    );
  }

  // ---------------------------------------------------------------------
  // Контент
  // ---------------------------------------------------------------------

  /// Слово потрібною мовою: основна беремо з відбору, іншу з запису.
  WordEntry? _entryFor(WordMatch match, Language lang) =>
      lang == language ? match.entry : match.record.entry(lang);

  AudioContent? _audioFor(MemoryAudioPlace place, AudioContent? audio) =>
      _hasAudio && audioPlace == place ? audio : null;

  AudioContent? _createAudio(
    WordMatch match,
    String? part,
    MemoryAudioSource source,
    Language wordLanguage,
  ) {
    final file = switch (source) {
      MemoryAudioSource.none => null,
      MemoryAudioSource.word => _entryFor(match, wordLanguage)?.audio,
      MemoryAudioSource.syllable || MemoryAudioSource.letter =>
        part == null ? null : syllableAudio[normalizeWordKey(part)],
    };

    final path = file?.trim();

    if (path == null || path.isEmpty) return null;

    return AudioContent.fixed(AudioPaths.resolvePronunciation(path));
  }

  /// Контент однієї картки. Якщо елемента немає, але є аудіо, картка стає
  /// самостійним аудіо. Повертає null, якщо бракує потрібного ресурсу
  /// (або картки немає взагалі).
  TaskContent? _createCard(
    WordMatch match,
    String? syllable,
    MatchingColumnElement element,
    Language cardLanguage,
    AudioContent? audio,
  ) {
    switch (element) {
      case MatchingColumnElement.none:
        return audio;

      case MatchingColumnElement.image:
        return createPictureContent(
          match.concept,
          audio: audio,
          source: filter.pictureSource,
        );

      case MatchingColumnElement.word:
        final entry = _entryFor(match, cardLanguage);
        if (entry == null) return null;

        return TextContent(
          textCase.format(entry.word, cardLanguage),
          audio: audio,
        );

      case MatchingColumnElement.syllable:
      case MatchingColumnElement.letter:
        if (syllable == null) return null;

        return TextContent(textCase.format(syllable, language), audio: audio);
    }
  }

  /// Ключ видимого вмісту картки (аудіо до уваги не береться).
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
  final List<MemoryPair> pairs;
}
