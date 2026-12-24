import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/audio_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/target_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';

void main() {
  TargetContent text(String value, [TargetFrame frame = TargetFrame.auto]) =>
      TargetContent(target: TextContent(value), frame: frame);

  test('auto: кубик для літери та складу', () {
    expect(text('А').usesCube, isTrue);
    expect(text('МА').usesCube, isTrue);
    expect(text('СТО').usesCube, isTrue);
  });

  test('auto: без кубика для слова, пробілу й порожнього тексту', () {
    expect(text('МАМА').usesCube, isFalse);
    expect(text('А Б').usesCube, isFalse);
    expect(text('').usesCube, isFalse);
  });

  test('auto: без кубика для нетекстової цілі', () {
    final target = TargetContent(target: AudioContent.fixed('a.mp3'));

    expect(target.usesCube, isFalse);
  });

  test('cube і none мають пріоритет над довжиною', () {
    expect(text('МАМА', TargetFrame.cube).usesCube, isTrue);
    expect(text('А', TargetFrame.none).usesCube, isFalse);
  });
}
