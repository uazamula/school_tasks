import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/slot_widths.dart';

void main() {
  test('без прив\'язки бере значення слота', () {
    const config = SlotAssemblyUiConfig(
      slotFontSize: 30,
      slotHeight: 50,
      slotMinWidth: 20,
      slotWidthPerCharacter: 18,
    );

    final metrics = SlotMetrics.resolve(config, bubbleFontSize: 40);

    expect(metrics.fontSize, 30);
    expect(metrics.height, 50);
    expect(metrics.minWidth, 20);
    expect(metrics.widthPerCharacter, 18);
  });

  test('з прив\'язкою рахує від шрифту бульбашки', () {
    const config = SlotAssemblyUiConfig(slotMatchesBubble: true);

    final metrics = SlotMetrics.resolve(config, bubbleFontSize: 40);

    expect(metrics.fontSize, 40);
    expect(metrics.height, 60);
    expect(metrics.minWidth, 30);
    expect(metrics.widthPerCharacter, closeTo(28, 1e-9));
  });
}
