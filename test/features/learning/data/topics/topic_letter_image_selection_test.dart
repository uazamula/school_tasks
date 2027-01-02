import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/topics/letter_start.dart';
import 'package:school_tasks/features/learning/data/topics/topic_letter_image_selection.dart';

void main() {
  for (final item in LetterStart.all) {
    test('tasks are generated for ${item.letter}', () {
      final topic = TopicLettersImageSelection.create(item);

      expect(topic.dataSource.getData(), hasLength(item.tasks));
    });
  }

  test('letter topic ids are unique', () {
    final ids = [for (final item in LetterStart.all) item.id];

    expect(ids.toSet(), hasLength(ids.length));
  });
}
