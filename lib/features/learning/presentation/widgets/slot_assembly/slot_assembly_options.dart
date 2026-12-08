import 'dart:math';

import 'package:flutter/material.dart';

import 'package:school_tasks/core/theme/app_spacing.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/bubble_geometry.dart';
import 'package:school_tasks/features/learning/presentation/widgets/slot_assembly/pop_on_hide.dart';

class SlotAssemblyOptions extends StatelessWidget {
  const SlotAssemblyOptions({
    super.key,
    required this.itemWidths,
    required this.maxRowWidth,
    required this.isOptionVisible,
    required this.optionKey,
    required this.optionBuilder,
    this.spacing = AppSpacing.md,
    this.popOnPick = false,
  });

  /// Ширина кожного варіанта; довжина списку — кількість варіантів.
  final List<double> itemWidths;

  /// Найбільша ширина ряду (на вузьких екранах обмежується доступною).
  final double maxRowWidth;

  /// Відстань між бульбашками по горизонталі й між рядами.
  final double spacing;

  /// Чи лопаються вибрані варіанти (режим натискання без польоту).
  final bool popOnPick;

  final bool Function(int index) isOptionVisible;
  final Key Function(int index) optionKey;
  final Widget Function(int index) optionBuilder;

  Widget _buildOptionSlot(int index) {
    return PopOnHide(
      key: ValueKey(index),
      hidden: !isOptionVisible(index),
      pop: popOnPick,
      child: KeyedSubtree(key: optionKey(index), child: optionBuilder(index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final limit = constraints.hasBoundedWidth
            ? min(maxRowWidth, constraints.maxWidth)
            : maxRowWidth;

        final rows = BubbleRowPacker.pack(
          widths: itemWidths,
          maxRowWidth: limit,
          spacing: spacing,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
              if (rowIndex > 0) SizedBox(height: spacing),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (
                    var columnIndex = 0;
                    columnIndex < rows[rowIndex].length;
                    columnIndex++
                  ) ...[
                    if (columnIndex > 0) SizedBox(width: spacing),
                    _buildOptionSlot(rows[rowIndex][columnIndex]),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
