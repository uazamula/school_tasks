import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/topic/learning_node_style.dart';

void main() {
  const parent = LearningNodeStyle(
    tileTone: TileTone.blue,
    resultTone: TileTone.orange,
  );

  test('незадані тони беруться від батьківського', () {
    final style = const LearningNodeStyle().inheritFrom(parent);

    expect(style.tileTone, TileTone.blue);
    expect(style.resultTone, TileTone.orange);
  });

  test('власний тон перекриває лише своє поле', () {
    const own = LearningNodeStyle(tileTone: TileTone.green);
    final style = own.inheritFrom(parent);

    expect(style.tileTone, TileTone.green);
    expect(style.resultTone, TileTone.orange);
  });
}
