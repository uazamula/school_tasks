import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/read_aloud_sequence.dart';

void main() {
  late List<String> log;
  late ReadAloudSequence sequence;

  ReadAloudSequence create(Future<void> Function(int) playSlot) =>
      ReadAloudSequence(
        slotCount: 2,
        playSlot: playSlot,
        playWord: () async => log.add('слово'),
        onHighlight: (slots) => log.add('$slots'),
        minStep: Duration.zero,
        pause: Duration.zero,
        wordPause: Duration.zero,
      );

  setUp(() => log = []);

  test('склади по черзі, потім усе слово', () async {
    sequence = create((i) async => log.add('склад $i'));
    await sequence.run();

    expect(log, [
      '{0}',
      'склад 0',
      '{}',
      '{1}',
      'склад 1',
      '{}',
      '{0, 1}',
      'слово',
      '{}',
    ]);
  });

  test('skip завершує одразу', () async {
    sequence = create((i) {
      sequence.skip();
      return Completer<void>().future;
    });
    await sequence.run();

    expect(log, ['{0}', '{}']);
  });
}
