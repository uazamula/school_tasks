/// Незавершена серія теми та витрачений на неї час.
class SavedStreak {
  const SavedStreak({required this.streak, required this.elapsed});

  final int streak;
  final Duration elapsed;

  List<String> encode() => ['$streak', '${elapsed.inMilliseconds}'];

  /// null, якщо даних немає або вони пошкоджені.
  static SavedStreak? decode(List<String>? value) {
    if (value == null || value.length != 2) return null;

    final streak = int.tryParse(value[0]);
    final millis = int.tryParse(value[1]);

    if (streak == null || streak <= 0 || millis == null || millis < 0) {
      return null;
    }

    return SavedStreak(
      streak: streak,
      elapsed: Duration(milliseconds: millis),
    );
  }

  /// false, якщо мету вже досягнуто або час вичерпано
  /// (наприклад, змінили налаштування теми).
  bool isUsable({int? goal, Duration? countdown}) =>
      (goal == null || streak < goal) &&
      (countdown == null || elapsed < countdown);
}
