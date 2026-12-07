import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_assembly_typing.dart';

void main() {
  SlotAssemblyTyping typing({
    bool caseSensitive = false,
    List<String> targets = const [],
  }) => SlotAssemblyTyping(
    KeyMatcher(Language.uk, caseSensitive: caseSensitive, targets: targets),
  );

  group('SlotAssemblyTyping', () {
    test('набір префікса і завершення; регістр неважливий', () {
      final t = typing()..syncTarget(0, 'РИ');

      expect(t.press('р'), TypingResult.progress);
      expect(t.typedText, 'Р');
      expect(t.press('и'), TypingResult.complete);
      expect(t.typedText, 'РИ');
    });

    test('хибний символ лишає буфер', () {
      final t = typing()..syncTarget(0, 'РИ');

      t.press('р');
      expect(t.press('а'), TypingResult.wrong);
      expect(t.typedCount, 1);
      expect(t.press('и'), TypingResult.complete);
    });

    test('caseSensitive: інший регістр — помилка', () {
      final t = typing(caseSensitive: true)..syncTarget(0, 'РИ');

      expect(t.press('р'), TypingResult.wrong);
      expect(t.press('Р'), TypingResult.progress);
    });

    test('символ іншої абетки — foreign', () {
      final t = typing()..syncTarget(0, 'РИ');

      expect(t.press('q'), TypingResult.foreign);
      expect(t.typedCount, 0);
    });

    test('апострофи вважаються однаковими', () {
      final t = typing(targets: ["м'я"])..syncTarget(0, "м'я");

      expect(t.press('м'), TypingResult.progress);
      expect(t.press('ʼ'), TypingResult.progress);
      expect(t.press('я'), TypingResult.complete);
    });

    test('без цілі або після завершення — noTarget', () {
      final t = typing()..syncTarget(0, null);
      expect(t.press('р'), TypingResult.noTarget);

      t
        ..syncTarget(0, 'Р')
        ..press('р');
      expect(t.press('р'), TypingResult.noTarget);
    });

    test('syncTarget: інший слот скидає буфер, той самий — ні', () {
      final t = typing()..syncTarget(0, 'РИ');
      t.press('р');

      t.syncTarget(0, 'РИ');
      expect(t.typedCount, 1);

      t.syncTarget(1, 'БА');
      expect(t.typedCount, 0);
    });

    test('reset', () {
      final t = typing()..syncTarget(0, 'РИ');
      t.press('р');
      t.reset();

      expect(t.typedText, '');
    });
  });
}
