import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/data/learning_content.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_id_audit.dart';

void main() {
  test('ids тем проєкту', () {
    final report = TopicIdAudit.run(
      nodes: LearningContent.items,
      topicIds: {
        for (final e in LearningContent.topics.entries) e.key: e.value.id,
      },
    );

    debugPrint(report.warnings.join('\n'));
    expect(report.errors, isEmpty, reason: report.errors.join('\n'));
  });
}
