import 'package:flutter/material.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';

/// Результат натискання клавіші в слоті, що набирається.
enum TypingResult {
  /// Правильний символ, слот ще не набрано.
  progress,

  /// Правильний останній символ: слот набрано повністю.
  complete,

  /// Хибний символ (буфер лишається).
  wrong,

  /// Літера правильна, регістр не той, а підказка замість помилки.
  wrongCase,

  /// Символ без значення для завдання (інша розкладка тощо).
  foreign,

  /// Немає тексту для набору.
  noTarget,
}

/// Буфер набору правильного тексту наступного слота. Чиста логіка.
///
/// Символи приймаються, якщо разом з буфером утворюють префікс цілі.
/// Після хибного символу буфер лишається, як у FallingWords.
class SlotAssemblyTyping {
  SlotAssemblyTyping(this.matcher);

  final KeyMatcher matcher;

  int? _slot;
  List<String> _chars = const [];
  int _typed = 0;

  /// Набраний префікс (у регістрі цілі).
  String get typedText => _chars.take(_typed).join();

  int get typedCount => _typed;

  /// Задає ціль: слот і його правильний текст (null — нічого набирати).
  /// Буфер скидається, якщо слот або текст змінилися.
  void syncTarget(int? slot, String? text) {
    final chars = text == null ? const <String>[] : text.characters.toList();

    if (slot != _slot || chars.join() != _chars.join()) {
      _typed = 0;
    }

    _slot = slot;
    _chars = chars;
  }

  void reset() => _typed = 0;

  TypingResult press(String char) {
    if (!matcher.isKnown(char)) return TypingResult.foreign;
    if (_chars.isEmpty || _typed >= _chars.length) return TypingResult.noTarget;

    switch (matcher.compare(char, _chars[_typed])) {
      case KeyMatch.match:
        _typed++;
        return _typed >= _chars.length
            ? TypingResult.complete
            : TypingResult.progress;

      case KeyMatch.wrongCase:
        return matcher.wrongCase == WrongCaseBehavior.hint
            ? TypingResult.wrongCase
            : TypingResult.wrong;

      case KeyMatch.mismatch:
        return TypingResult.wrong;
    }
  }
}
