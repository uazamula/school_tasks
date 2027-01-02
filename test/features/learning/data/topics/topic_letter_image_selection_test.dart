import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/topics/letter_topic.dart';
import 'package:school_tasks/features/learning/data/topics/topic_letter_image_selection.dart';

void main() {
  for (final item in LetterTopic.all) {
    test('tasks are generated for ${item.id}', () {
      final topic = TopicLettersImageSelection.create(item);

      expect(topic.dataSource.getData(), hasLength(item.tasks));
    });
  }

  test('letter topic ids are unique', () {
    final ids = [for (final item in LetterTopic.all) item.id];

    expect(ids.toSet(), hasLength(ids.length));
  });
}
