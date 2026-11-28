import 'package:school_tasks/features/learning/domain/grid_position.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/content_grid.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/selection_mode.dart';

/// Перетягування по сітці: вимкнено або виділення прямої лінії.
enum PositionDragMode { none, line }

class PositionSelectionTaskData extends TaskData {
  const PositionSelectionTaskData({
    required super.prompt,
    required this.grid,
    required this.correctPositions,
    required this.selectionMode,
    this.requiresConfirmation = false,
    this.dragMode = PositionDragMode.none,
    this.contentScale = 0.55,
    this.maxHeightFraction = 0.45,
  });

  final ContentGrid grid;
  final List<GridPosition> correctPositions;
  final SelectionMode selectionMode;
  final bool requiresConfirmation;
  final PositionDragMode dragMode;
  final double contentScale;
  final double maxHeightFraction;
}
