import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/word_input_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/generation/linguistic/word_target_selector.dart';
import 'package:school_tasks/features/learning/domain/task_data/word_input_task_data.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_bank.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_builder.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_concept.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_entry.dart';

WordRecord record(String id, String word, {String? emoji}) => WordRecord(
  concept: WordConcept(id: id, emoji: emoji),
  entries: [WordEntry(language: Language.uk, word: word)],
);

List<WordInputTaskData> generate(
  List<WordRecord> records, {
  int count = 10,
  bool readAloud = false,
}) => WordInputTaskDataGenerator(
  bank: WordBank(records),
  taskCount: count,
  targetType: WordTargetType.image,
  readAloud: readAloud,
  printDiagnostics: false,
  random: Random(1),
).generate().cast<WordInputTaskData>();

void main() {
  test('слово розбивається на літери', () {
    final data = generate([record('cat', 'Кіт', emoji: '🐱')]).single;

    expect(data.answerLetters, ['к', 'і', 'т']);
    expect(data.distractorCount, 3);
    expect(data.readAloud, isNull);
  });

  test('слова без візуалу відсіюються', () {
    final data = generate([
      record('cat', 'кіт', emoji: '🐱'),
      record('house', 'дім'),
    ]);

    expect(data.length, 1);
  });

  test('однакові слова не повторюються', () {
    final data = generate([
      record('key1', 'ключ', emoji: '🔑'),
      record('key2', 'ключ', emoji: '💧'),
    ]);

    expect(data.length, 1);
  });

  test('не більше за taskCount', () {
    final data = generate([
      record('cat', 'кіт', emoji: '🐱'),
      record('house', 'дім', emoji: '🏠'),
    ], count: 1);

    expect(data.length, 1);
  });

  test('readAloud без аудіо слова', () {
    final data = generate([
      record('cat', 'кіт', emoji: '🐱'),
    ], readAloud: true).single;

    expect(data.readAloud, isNotNull);
    expect(data.readAloud!.wordAudio, isNull);
  });
}
