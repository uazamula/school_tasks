import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../domain/tasks/content/audio_content.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/word_content/audio_paths.dart';
import '../../../domain/word_content/language.dart';
import '../../../domain/word_content/word_bank.dart';
import '../../../domain/word_content/word_entry.dart';
import '../../../domain/word_content/word_filter.dart';
import '../../../domain/word_content/word_text.dart';
import 'matching_text_case.dart';
import 'word_picture.dart';

/// Що показано в цілі завдання зі слів банку.
enum WordTargetType {
  image,
  word,
  imageWithAudio,
  wordWithAudio,
  audio;

  /// Чи показує ціль слово.
  bool get showsWord => this == word || this == wordWithAudio;

  /// Чи має ціль аудіо.
  bool get hasAudio =>
      this == imageWithAudio || this == wordWithAudio || this == audio;
}

/// Відбір слів банку та створення цілей: спільна частина генераторів.
class WordTargetSelector {
  const WordTargetSelector({
    required this.targetType,
    this.filter = const WordFilter(),
    this.language = Language.uk,
    this.targetLanguage,
    this.targetAudioLanguage,
    this.textCase = MatchingTextCase.unchanged,
  });

  final WordTargetType targetType;
  final WordFilter filter;

  /// Мова слова, яке складають.
  final Language language;

  /// Мова слова в цілі. null: основна.
  final Language? targetLanguage;

  /// Мова аудіо в цілі. null: [targetLanguage], інакше основна.
  final Language? targetAudioLanguage;

  /// Регістр слова в цілі.
  final MatchingTextCase textCase;

  Language get _targetLang => targetLanguage ?? language;

  Language get _targetAudioLang => targetAudioLanguage ?? _targetLang;

  /// Озвучка слова. null, якщо її немає.
  static AudioContent? wordAudio(WordEntry? entry) {
    final path = entry?.audio?.trim();
    if (path == null || path.isEmpty) return null;

    return AudioContent.fixed(AudioPaths.resolvePronunciation(path));
  }

  /// [hasUnits] відсіює слова, які генератор не може розбити на частини;
  /// [unitsStage] це назва цього етапу у воронці.
  WordTargetSelection select(
    WordBank bank, {
    required String unitsStage,
    required bool Function(WordMatch) hasUnits,
    Map<String, String> syllableAudio = const {},
  }) {
    final targets = <String, TaskContent>{};
    final usedWordKeys = <String>{};

    // Слова без потрібного перекладу відсіюються.
    final extraLanguages = <Language>{
      if (targetType.showsWord) _targetLang,
      if (targetType.hasAudio) _targetAudioLang,
    }..remove(language);

    final effectiveFilter = extraLanguages.isEmpty
        ? filter
        : filter.copyWith(
            requiredLanguages: {...filter.requiredLanguages, ...extraLanguages},
          );

    var funnel = effectiveFilter
        .apply(bank, language, syllableAudio: syllableAudio)
        .refine(unitsStage, hasUnits);

    // Потрібні ресурси для цілі (картинка, аудіо слова).
    funnel = funnel.refine('ресурси цілі', (m) {
      final target = _createTarget(m);
      if (target == null) return false;

      targets[m.record.id] = target;
      return true;
    });

    // Ціль іншою мовою не має збігатися зі словом (radar / radar).
    if (targetType.showsWord && _targetLang != language) {
      funnel = funnel.refine('збіг цілі зі словом', (m) {
        final target = _entryFor(m, _targetLang)?.word ?? '';
        return normalizeWordKey(target) != normalizeWordKey(m.entry.word);
      });
    }

    // Однакові слова (омоніми різних концептів) не повторюються.
    funnel = funnel.refine('унікальність слова', (m) {
      final key = normalizeWordKey(m.entry.word);
      return key.isNotEmpty && usedWordKeys.add(key);
    });

    return WordTargetSelection(funnel: funnel, targets: targets);
  }

  /// Основну мову беремо з відбору, іншу із запису.
  WordEntry? _entryFor(WordMatch match, Language lang) =>
      lang == language ? match.entry : match.record.entry(lang);

  TaskContent? _createTarget(WordMatch match) {
    AudioContent? audio;

    if (targetType.hasAudio) {
      audio = wordAudio(_entryFor(match, _targetAudioLang));
      if (audio == null) return null;
    }

    switch (targetType) {
      case WordTargetType.image:
      case WordTargetType.imageWithAudio:
        return createPictureContent(
          match.concept,
          audio: audio,
          source: filter.pictureSource,
        );

      case WordTargetType.word:
      case WordTargetType.wordWithAudio:
        final entry = _entryFor(match, _targetLang);
        if (entry == null) return null;

        return TextContent(
          textCase.format(entry.word, _targetLang),
          audio: audio,
        );

      case WordTargetType.audio:
        return audio;
    }
  }
}

/// Результат відбору: слова з воронкою та їхні цілі.
class WordTargetSelection {
  const WordTargetSelection({required this.funnel, required this.targets});

  final WordFilterResult funnel;

  /// id концепту → контент цілі.
  final Map<String, TaskContent> targets;

  /// До [count] випадкових слів; у debug друкує воронку.
  List<WordMatch> pick({
    required int count,
    required Random random,
    required String label,
    bool printDiagnostics = true,
  }) {
    final matches = [...funnel.matches]..shuffle(random);

    if (kDebugMode && printDiagnostics) {
      final rules = funnel.rulesReport;
      debugPrint(
        '$label: ${funnel.funnel} (потрібно: $count)'
        '${rules.isEmpty ? '' : '\n$rules'}',
      );
    }

    if (kDebugMode && matches.length < count) {
      debugPrint(
        '$label: слів ${matches.length}, потрібно $count. '
        'Воронка: ${funnel.funnel}.',
      );
    }

    return matches.take(count).toList();
  }
}
