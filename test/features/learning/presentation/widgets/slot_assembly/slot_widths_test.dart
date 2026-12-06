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
      List<double> correct = const [2, 4],
      List<double?> shown = const [null, null],
      double? maxWidth,
    }) => SlotWidths.compute(
      correctWeights: correct,
      shownTextWidths: shown,
      mode: mode,
      widthPerChar: 26,
      maxWidth: maxWidth,
    );

    test('average: усі за середнім, не менше двох символів', () {
      expect(compute(SlotWidthMode.average), [78, 78]);
      expect(compute(SlotWidthMode.average, correct: [1, 1]), [52, 52]);
    });

    test('average: обмежується maxWidth', () {
      expect(compute(SlotWidthMode.average, correct: [20, 30], maxWidth: 280), [
        280,
        280,
      ]);
    });

    test('perCorrectAnswer: за своєю відповіддю, з обмеженням', () {
      expect(compute(SlotWidthMode.perCorrectAnswer), [52, 104]);
      expect(
        compute(
          SlotWidthMode.perCorrectAnswer,
          correct: [2, 30],
          maxWidth: 280,
        ),
        [52, 280],
      );
    });

    test('growing: порожні мають початкову ширину (середнє)', () {
      // Середнє 3 символи → 78.
      expect(compute(SlotWidthMode.growing), [78, 78]);
    });

    test('growing: заповнений слот — ширина тексту з відступами', () {
      // «о» (20) і «лень» (90): слот може бути вужчим за початковий.
      expect(compute(SlotWidthMode.growing, correct: [1, 4], shown: [20, 90]), [
        32,
        102,
      ]);
    });

    test('growing: обмежується maxWidth', () {
      expect(
        compute(SlotWidthMode.growing, shown: [500, null], maxWidth: 280),
        [280, 78],
      );
    });

    test('без слотів — порожній результат', () {
      expect(compute(SlotWidthMode.average, correct: [], shown: []), isEmpty);
    });
  });
}
