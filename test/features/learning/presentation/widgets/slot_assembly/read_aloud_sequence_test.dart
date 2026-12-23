import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/read_aloud_sequence.dart';

void main() {
  late List<String> log;
  late ReadAloudSequence sequence;

  ReadAloudSequence create(
    Future<void> Function(int) playSlot, {
    int slotCount = 2,
  }) => ReadAloudSequence(
    slotCount: slotCount,
    playSlot: playSlot,
    playWord: () async => log.add('слово'),
    onHighlight: (slots) => log.add('$slots'),
    startPause: Duration.zero,
    minStep: Duration.zero,
    pause: Duration.zero,
    wordPause: Duration.zero,
  );

  setUp(() => log = []);

  test('склади по черзі, потім усе слово', () async {
    sequence = create((i) async => log.add('склад $i'));
    await sequence.run();

    expect(log, [
      '{0}', 'склад 0', '{}', '{1}', 'склад 1', //
      '{}', '{0, 1}', 'слово', '{}', //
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

  test('один склад: лише слово', () async {
    sequence = create((i) async => log.add('склад $i'), slotCount: 1);
    await sequence.run();

    expect(log, ['{0}', 'слово', '{}']);
  });
}
