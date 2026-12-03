import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';

/// Результат натискання клавіші в грі з падаючими літерами.
enum KeyPressKind {
  /// Збігається з найнижчою літерою: літеру зараховано.
  hit,

  /// Не збігається з найнижчою літерою: це помилка.
  wrong,

  /// Символ поза абеткою мови (інша розкладка): ігнорується.
  foreign,

  /// На екрані немає літер: ігнорується.
  noTarget,

  /// Літера правильна, але регістр не той, а тема просить лише підказку.
  wrongCase,
}

/// Стан падаючих літер без залежності від Flutter.
///
/// Усі літери падають з однаковою швидкістю, тому найнижча нерозв'язана
/// літера завжди найстаріша. Тому достатньо черги: зараховується лише
/// голова черги. Літера з індексом i з'являється в момент
/// startDelay + i * spawnInterval й падає fallDuration.
class FallingLettersGame {
  FallingLettersGame({
    required List<String> letters,
    required this.matcher,
    required this.fallDuration,
    required this.spawnInterval,
    this.startDelay = Duration.zero,
  }) : letters = List.unmodifiable(letters) {
    if (letters.isEmpty) {
      throw ArgumentError('letters must not be empty.');
    }
    if (fallDuration <= Duration.zero || spawnInterval <= Duration.zero) {
      throw ArgumentError('fallDuration and spawnInterval must be positive.');
    }
  }

  final List<String> letters;
  final KeyMatcher matcher;
  final Duration fallDuration;
  final Duration spawnInterval;
  final Duration startDelay;

  Duration _elapsed = Duration.zero;

  /// Індекс найнижчої нерозв'язаної літери (голова черги).
  int _head = 0;

  int _popped = 0;
  int _missed = 0;
  int _wrongPresses = 0;

  int get total => letters.length;

  int get popped => _popped;

  int get missed => _missed;

  int get wrongPresses => _wrongPresses;

  int get resolved => _popped + _missed;

  bool get isComplete => _head >= letters.length;

  Duration get elapsed => _elapsed;

  /// Повна тривалість гри до розв'язання останньої літери.
  Duration get totalDuration =>
      startDelay + spawnInterval * (letters.length - 1) + fallDuration;

  Duration spawnTimeOf(int index) => startDelay + spawnInterval * index;

  /// Прогрес падіння літери: 0 — угорі, 1 — унизу.
  double progressOf(int index) {
    final value =
        (_elapsed - spawnTimeOf(index)).inMicroseconds /
        fallDuration.inMicroseconds;

    return value.clamp(0.0, 1.0);
  }

  /// Індекси літер, які зараз на екрані, від найнижчої до найвищої.
  List<int> get visibleIndices {
    final result = <int>[];

    for (var i = _head; i < letters.length; i++) {
      if (spawnTimeOf(i) > _elapsed) break;
      result.add(i);
    }

    return result;
  }

  /// Оновлює час гри. Повертає індекси літер, що впали (пропущені).
  List<int> tick(Duration elapsed) {
    if (elapsed < _elapsed) return const [];

    _elapsed = elapsed;

    final missedNow = <int>[];

    while (_head < letters.length &&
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

    switch (matcher.compare(char, letters[_head])) {
      case KeyMatch.match:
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
