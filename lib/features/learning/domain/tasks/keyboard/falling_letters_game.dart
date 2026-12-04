import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';

/// Результат натискання клавіші в грі з падаючими елементами.
enum KeyPressKind {
  /// Правильний останній символ елемента: елемент зараховано.
  hit,

  /// Правильний символ, але елемент ще не завершено (слово, фраза).
  progress,

  /// Не збігається з очікуваним символом: це помилка.
  wrong,

  /// Літера правильна, але регістр не той, а тема просить лише підказку.
  wrongCase,

  /// Символ, що не має значення для завдання (інша розкладка тощо).
  foreign,

  /// На екрані немає елементів: ігнорується.
  noTarget,
}

/// Стан падаючих елементів без залежності від Flutter.
///
/// Усі елементи падають з однаковою швидкістю, тому найнижчий нерозв'язаний
/// елемент завжди найстаріший. Тому достатньо черги: набирається лише голова
/// черги, символ за символом. Елемент i з'являється в момент spawnTimes[i]
/// і падає fallDuration.
class FallingLettersGame {
  /// Рівні інтервали між появами (режим літер).
  FallingLettersGame({
    required List<String> items,
    required KeyMatcher matcher,
    required Duration fallDuration,
    required Duration spawnInterval,
    Duration startDelay = Duration.zero,
  }) : this.scheduled(
         items: items,
         matcher: matcher,
         fallDuration: fallDuration,
         spawnTimes: [
           for (var i = 0; i < items.length; i++)
             startDelay + spawnInterval * i,
         ],
       );

  /// Довільний розклад появ (режим слів); часи мають строго зростати.
  FallingLettersGame.scheduled({
    required List<String> items,
    required this.matcher,
    required this.fallDuration,
    required List<Duration> spawnTimes,
  }) : items = List.unmodifiable(items),
       spawnTimes = List.unmodifiable(spawnTimes),
       _chars = [for (final item in items) item.characters.toList()],
       _typed = List<int>.filled(items.length, 0) {
    if (items.isEmpty) {
      throw ArgumentError('items must not be empty.');
    }
    if (items.any((item) => item.isEmpty)) {
      throw ArgumentError('items must not contain empty strings.');
    }
    if (spawnTimes.length != items.length) {
      throw ArgumentError('spawnTimes must match items.');
    }
    if (fallDuration <= Duration.zero) {
      throw ArgumentError('fallDuration must be positive.');
    }
    for (var i = 1; i < spawnTimes.length; i++) {
      if (spawnTimes[i] <= spawnTimes[i - 1]) {
        throw ArgumentError('spawnTimes must be strictly increasing.');
      }
    }
  }

  final List<String> items;
  final KeyMatcher matcher;
  final Duration fallDuration;
  final List<Duration> spawnTimes;

  /// Символи кожного елемента (за графемами).
  final List<List<String>> _chars;

  /// Скільки символів набрано в кожному елементі.
  final List<int> _typed;

  Duration _elapsed = Duration.zero;

  /// Індекс найнижчого нерозв'язаного елемента (голова черги).
  int _head = 0;

  int _popped = 0;
  int _missed = 0;
  int _correctChars = 0;
  int _wrongPresses = 0;

  int get total => items.length;

  /// Скільки елементів зараховано повністю.
  int get popped => _popped;

  /// Скільки елементів впало.
  int get missed => _missed;

  /// Скільки символів набрано правильно (разом із тими, що в пропущених).
  int get correctChars => _correctChars;

  int get totalChars => _chars.fold<int>(0, (sum, chars) => sum + chars.length);

  int get wrongPresses => _wrongPresses;

  int get resolved => _popped + _missed;

  bool get isComplete => _head >= items.length;

  Duration get elapsed => _elapsed;

  /// Повна тривалість гри до розв'язання останнього елемента.
  Duration get totalDuration => spawnTimes.last + fallDuration;

  Duration spawnTimeOf(int index) => spawnTimes[index];

  List<String> charsOf(int index) => _chars[index];

  /// Скільки символів набрано в елементі (для пропущених — на момент падіння).
  int typedOf(int index) => _typed[index];

  /// Прогрес падіння: 0 — угорі, 1 — унизу.
  double progressOf(int index) {
    final value =
        (_elapsed - spawnTimeOf(index)).inMicroseconds /
        fallDuration.inMicroseconds;

    return value.clamp(0.0, 1.0);
  }

  /// Індекси елементів, які зараз на екрані, від найнижчого до найвищого.
  List<int> get visibleIndices {
    final result = <int>[];

    for (var i = _head; i < items.length; i++) {
      if (spawnTimeOf(i) > _elapsed) break;
      result.add(i);
    }

    return result;
  }

  /// Оновлює час гри. Повертає індекси елементів, що впали (пропущені).
  List<int> tick(Duration elapsed) {
    if (elapsed < _elapsed) return const [];

    _elapsed = elapsed;

    final missedNow = <int>[];

    while (_head < items.length &&
        _elapsed >= spawnTimeOf(_head) + fallDuration) {
      missedNow.add(_head);
      _head++;
      _missed++;
    }

    return missedNow;
  }

  /// Обробляє натискання клавіші.
  KeyPressKind press(String char) {
    if (!matcher.isKnown(char)) return KeyPressKind.foreign;

    if (isComplete || spawnTimeOf(_head) > _elapsed) {
      return KeyPressKind.noTarget;
    }

    final chars = _chars[_head];

    switch (matcher.compare(char, chars[_typed[_head]])) {
      case KeyMatch.match:
        _typed[_head]++;
        _correctChars++;

        if (_typed[_head] < chars.length) return KeyPressKind.progress;

        _head++;
        _popped++;
        return KeyPressKind.hit;

      case KeyMatch.wrongCase:
        if (matcher.wrongCase == WrongCaseBehavior.hint) {
          return KeyPressKind.wrongCase;
        }
        _wrongPresses++;
        return KeyPressKind.wrong;

      case KeyMatch.mismatch:
        _wrongPresses++;
        return KeyPressKind.wrong;
    }
  }
}
