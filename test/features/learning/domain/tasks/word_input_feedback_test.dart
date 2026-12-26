import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/tasks/word_input_feedback.dart';

void main() {
  test('усі літери правильні', () {
    expect(WordInputFeedback.compare(['к', 'і', 'т'], ['к', 'і', 'т']), [
      true,
      true,
      true,
    ]);
  });

  test('порівнює по позиціях', () {
    expect(WordInputFeedback.compare(['т', 'і', 'к'], ['к', 'і', 'т']), [
      false,
      true,
      false,
    ]);
  });

  test('повтори літер не плутаються', () {
    expect(
      WordInputFeedback.compare(['м', 'м', 'а', 'а'], ['м', 'а', 'м', 'а']),
      [true, false, false, true],
    );
  });

  test('ненабрані позиції неправильні', () {
    expect(WordInputFeedback.compare(['к'], ['к', 'і']), [true, false]);
  });
}
