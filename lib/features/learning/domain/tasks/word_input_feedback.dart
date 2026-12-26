/// Фідбек завдання «набери слово».
abstract final class WordInputFeedback {
  /// Скільки показуються набрані літери, перш ніж неправильні заміняться.
  static const Duration correctionDelay = Duration(milliseconds: 1100);

  /// Для кожної позиції відповіді: чи набрано правильну літеру.
  static List<bool> compare(List<String> typed, List<String> answer) => [
    for (var i = 0; i < answer.length; i++)
      i < typed.length && typed[i] == answer[i],
  ];
}
