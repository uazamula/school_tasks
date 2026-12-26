import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/evaluation/saved_streak.dart';

void main() {
  const value = SavedStreak(streak: 3, elapsed: Duration(seconds: 20));

  test('кодування і декодування', () {
    final decoded = SavedStreak.decode(value.encode())!;

    expect(decoded.streak, 3);
    expect(decoded.elapsed, const Duration(seconds: 20));
  });

  test('пошкоджені дані дають null', () {
    expect(SavedStreak.decode(null), isNull);
    expect(SavedStreak.decode(['3']), isNull);
    expect(SavedStreak.decode(['a', '1']), isNull);
    expect(SavedStreak.decode(['0', '1']), isNull);
  });

  test('досягнута мета або вичерпаний час', () {
    expect(value.isUsable(), isTrue);
    expect(value.isUsable(goal: 3), isFalse);
    expect(value.isUsable(countdown: const Duration(seconds: 20)), isFalse);
  });
}
