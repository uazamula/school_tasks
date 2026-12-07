import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_assembly_content.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_widths.dart';

void main() {
  group('SlotAssemblyContent', () {
    test('умовна довжина тексту', () {
      expect(SlotAssemblyContent.textWeight('ра'), 2);
      expect(SlotAssemblyContent.textWeight(''), 0);
      // Підрядкова цифра важить 0.5.
      expect(SlotAssemblyContent.textWeight('H\u2082O'), 2.5);
    });

    test('вага та текст для різних значень', () {
      expect(SlotAssemblyContent.weight(null), 0);
      expect(SlotAssemblyContent.weight('ба'), 2);
      expect(SlotAssemblyContent.weight(const TextContent('риба')), 4);
      expect(SlotAssemblyContent.text(null), '');
      expect(SlotAssemblyContent.text(const TextContent('ра')), 'ра');
    });
  });

  group('SlotWidths.compute', () {
    List<double> compute(
        SlotWidthMode mode, {
          List<double> correct = const [60, 100],
          List<double?> shown = const [null, null],
          double? maxWidth,
        }) => SlotWidths.compute(
      correctWidths: correct,
      shownWidths: shown,
      mode: mode,
      padding: 2,
      minWidth: 56,
      maxWidth: maxWidth,
    );

    test('average: усі за середнім, не вужче мінімуму', () {
      expect(compute(SlotWidthMode.average), [84, 84]);
      expect(compute(SlotWidthMode.average, correct: [10, 10]), [56, 56]);
    });

    test('average: обмежується maxWidth', () {
      expect(
        compute(SlotWidthMode.average, correct: [400, 600], maxWidth: 280),
        [280, 280],
      );
    });

    test('perCorrectAnswer: за своєю відповіддю', () {
      expect(compute(SlotWidthMode.perCorrectAnswer), [64, 104]);
      expect(
        compute(
          SlotWidthMode.perCorrectAnswer,
          correct: [20, 400],
          maxWidth: 280,
        ),
        [56, 280],
      );
    });

    test('growing: порожні мають початкову (середню) ширину', () {
      expect(compute(SlotWidthMode.growing), [84, 84]);
    });

    test('growing: заповнений слот підлаштовується під текст', () {
      // «о» (20) і «лень» (90): вужчий і ширший за початкову ширину.
      expect(
        compute(SlotWidthMode.growing, correct: [20, 90], shown: [20, 90]),
        [56, 94],
      );
    });

    test('growing: обмежується maxWidth', () {
      expect(
        compute(SlotWidthMode.growing, shown: [500, null], maxWidth: 280),
        [280, 84],
      );
    });

    test('без слотів — порожній результат', () {
      expect(compute(SlotWidthMode.average, correct: [], shown: []), isEmpty);
    });
  });
}
