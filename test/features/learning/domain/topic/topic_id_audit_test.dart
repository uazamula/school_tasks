import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/topic/learning_node.dart';
import 'package:school_tasks/features/learning/domain/topic/learning_node_type.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_id_audit.dart';

LearningNode topic(String id) =>
    LearningNode(id: id, titleKey: id, type: LearningNodeType.topic);

void main() {
  test('коректні ids', () {
    final report = TopicIdAudit.run(
      nodes: [topic('a_1')],
      topicIds: {'a_1': 'a_1'},
    );

    expect(report.errors, isEmpty);
    expect(report.warnings, isEmpty);
  });

  test('дублікат, відсутня тема, різні ключ та id', () {
    final report = TopicIdAudit.run(
      nodes: [topic('a'), topic('a'), topic('b')],
      topicIds: {'a': 'x'},
    );

    expect(report.errors.length, 3);
  });

  test('зарезервований id і тема поза деревом', () {
    final report = TopicIdAudit.run(
      nodes: const [],
      topicIds: {'display': 'display'},
    );

    expect(report.errors.length, 1);
    expect(report.warnings.length, 1);
  });

  test('невідомі збережені ids без ключів налаштувань', () {
    final unknown = TopicIdAudit.unknownStoredIds(
      keys: {
        'topic_result_old',
        'topic_streak_gone',
        'topic_result_a',
        'topic_result_display',
        'themeMode',
      },
      knownIds: {'a'},
    );

    expect(unknown, {'old', 'gone'});
  });
}
