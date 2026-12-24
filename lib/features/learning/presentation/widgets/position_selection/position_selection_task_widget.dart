import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/cube_style.dart';
import '../../../domain/math/grid_position.dart';
import '../../../domain/results/task_result.dart';
import '../../../domain/task_data/position_selection_task_data.dart';
import '../../../domain/tasks/content/task_content.dart';
import '../../../domain/tasks/interactions/selection_interaction.dart';
import '../../../domain/tasks/position_selection_task.dart';
import '../../../domain/tasks/task_answer_state.dart';
import '../shared/confirm_button.dart';
import '../shared/cube_tile.dart';
import '../shared/immediate_pan_recognizer.dart';
import '../shared/task_interaction_layout.dart';

class PositionSelectionTaskWidget extends StatefulWidget {
  const PositionSelectionTaskWidget({
    super.key,
    required this.task,
    required this.result,
    required this.onTaskAnswered,
    this.interactionScrollable = false,
    required this.feedbackEnabled,
  });

  final PositionSelectionTask task;
  final TaskResult<List<GridPosition>, List<GridPosition>>? result;
  final ValueChanged<TaskResult<List<GridPosition>, List<GridPosition>>>
  onTaskAnswered;
  final bool interactionScrollable;
  final bool feedbackEnabled;

  @override
  State<PositionSelectionTaskWidget> createState() =>
      _PositionSelectionTaskWidgetState();
}

class _PositionSelectionTaskWidgetState
    extends State<PositionSelectionTaskWidget> {
  final List<GridPosition> _selectedPositions = [];
  GridPosition? _dragStart;
  Offset? _dragOrigin;
  bool _dragActive = false;

  // Мінімальний рух (логічні пікселі), після якого жест є перетягуванням.
  static const double _dragThreshold = 10;

  // Мертва зона (у клітинках): поки палець біля початкової клітинки, вибрана лише вона.
  static const double _deadZone = 0.6;

  // 8 напрямків за кутом atan2(рядок, стовпець), крок 45°: вправо, вниз-вправо, ...
  static const List<(int, int)> _directions = [
    (0, 1),
    (1, 1),
    (1, 0),
    (1, -1),
    (0, -1),
    (-1, -1),
    (-1, 0),
    (-1, 1),
  ];

  SelectionInteraction get _interaction =>
      widget.task.interaction as SelectionInteraction;

  bool get _isMultiple => _interaction.isMultiple;

  bool get _requiresConfirmation => _interaction.requiresConfirmation;

  bool get _isAnswered => widget.result?.isAnswered ?? false;

  @override
  void didUpdateWidget(covariant PositionSelectionTaskWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.task != widget.task) {
      _selectedPositions.clear();
      _resetDrag();
    }
  }

  @override
  Widget build(BuildContext context) {
    return TaskInteractionLayout(
      scrollable: widget.interactionScrollable,
      content: _buildGrid(),
      confirmation: _requiresConfirmation
          ? ConfirmButton(
              onPressed: _isAnswered || _selectedPositions.isEmpty
                  ? null
                  : _confirmAnswer,
            )
          : null,
    );
  }

  Widget _buildGrid() {
    final rows = widget.task.grid.rows;
    final columns = widget.task.grid.columns;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = MediaQuery.sizeOf(context);
        final maxHeight = screenSize.height * widget.task.maxHeightFraction;
        final maxWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : screenSize.width;

        final spacing =
            Theme.of(context).extension<CubeStyle>()?.spacing ?? 1.0;

        final horizontalSpacing = spacing * (columns - 1);

        final verticalSpacing = spacing * (rows - 1);

        final cellSize = (
          (maxWidth - horizontalSpacing) / columns,
          (maxHeight - verticalSpacing) / rows,
        );

        final size = cellSize.$1 < cellSize.$2 ? cellSize.$1 : cellSize.$2;

        final width = size * columns + horizontalSpacing;

        final height = size * rows + verticalSpacing;

        final geometry = _GridGeometry(
          rows: rows,
          columns: columns,
          cellSize: size,
          spacing: spacing,
        );

        final canTap = !_isAnswered;
        final canDrag =
            canTap &&
            _isMultiple &&
            widget.task.dragMode == PositionDragMode.line;

        return RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: {
            if (canTap)
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    () => TapGestureRecognizer(),
                    (recognizer) {
                      recognizer.onTapUp = (details) {
                        _onTapUp(details.localPosition, geometry);
                      };
                    },
                  ),
            if (canDrag)
              ImmediatePanRecognizer:
                  GestureRecognizerFactoryWithHandlers<ImmediatePanRecognizer>(
                    () => ImmediatePanRecognizer(),
                    (recognizer) {
                      recognizer.dragStartBehavior = DragStartBehavior.down;
                      recognizer.onStart = (details) {
                        _onDragStart(details.localPosition);
                      };
                      recognizer.onUpdate = (details) {
                        _onDragUpdate(details.localPosition, geometry);
                      };
                      recognizer.onEnd = (details) {
                        _onDragEnd(geometry);
                      };
                      recognizer.onCancel = () {
                        _resetDrag();
                      };
                    },
                  ),
          },
          child: SizedBox(
            width: width,
            height: height,
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: 1,
              ),
              itemCount: rows * columns,
              itemBuilder: (context, index) {
                final row = index ~/ columns;
                final column = index % columns;

                return _buildCell(
                  GridPosition(row: row + 1, column: column + 1),
                  widget.task.grid.cells[row][column],
                  size,
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildCell(
    GridPosition position,
    TaskContent content,
    double cellSize,
  ) {
    final isSelected = _selectedPositions.contains(position);

    final state = _getPositionState(position);

    final cube = Theme.of(context).extension<CubeStyle>();

    if (cube != null) {
      final cubeColors = switch (state) {
        TaskAnswerState.correct => cube.correct,
        TaskAnswerState.incorrect => cube.incorrect,
        TaskAnswerState.neutral => isSelected ? cube.selected : cube.normal,
      };

      return CubeTile(
        style: cube,
        colors: cubeColors,
        size: cellSize,
        pressed: isSelected,
        child: _buildContent(content, cellSize, cubeColors.content, cube),
      );
    }

    final colors = Theme.of(context).colorScheme;

    final backgroundColor = switch (state) {
      TaskAnswerState.correct => Colors.green,
      TaskAnswerState.incorrect => colors.error,
      TaskAnswerState.neutral => isSelected ? colors.primary : colors.surface,
    };
    final foregroundColor = switch (state) {
      TaskAnswerState.correct => Colors.white,
      TaskAnswerState.incorrect => colors.onError,
      TaskAnswerState.neutral =>
        isSelected ? colors.onPrimary : colors.onSurface,
    };
    return Material(
      color: backgroundColor,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.outline, width: 1),
        ),
        child: Center(child: _buildContent(content, cellSize, foregroundColor)),
      ),
    );
  }

  Widget _buildContent(
    TaskContent content,
    double cellSize,
    Color color, [
    CubeStyle? cube,
  ]) {
    if (content is EmojiContent) {
      final fontSize = cellSize * widget.task.contentScale;

      return Padding(
        padding: EdgeInsets.all(cellSize * 0.05),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            content.emoji,
            textAlign: TextAlign.center,
            textScaler: TextScaler.noScaling,
            style: TextStyle(fontSize: fontSize, height: 1.3),
            strutStyle: StrutStyle(
              fontSize: fontSize,
              height: 1.3,
              forceStrutHeight: true,
            ),
            textHeightBehavior: const TextHeightBehavior(
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
        ),
      );
    }

    if (content is TextContent) {
      return Padding(
        padding: EdgeInsets.all(cellSize * (cube == null ? 0.08 : 0.04)),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            content.text,
            textAlign: TextAlign.center,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontSize:
                  cellSize * (cube?.letterScale ?? widget.task.contentScale),
              fontWeight: cube?.letterWeight ?? FontWeight.w600,
              fontFamily: cube?.fontFamily,
              height: cube == null ? null : 1.0,
              color: color,
            ),
            textHeightBehavior: const TextHeightBehavior(
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
        ),
      );
    }

    if (content is ImageContent) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Image.asset(content.imagePath, fit: BoxFit.contain),
      );
    }

    return const SizedBox.shrink();
  }

  void _onPositionSelected(GridPosition position, bool isSelected) {
    if (_isAnswered) return;

    if (!_isMultiple && !_requiresConfirmation) {
      widget.onTaskAnswered(widget.task.checkAnswer([position]));
      return;
    }

    setState(() {
      if (!_isMultiple) {
        _selectedPositions
          ..clear()
          ..add(position);
        return;
      }

      if (isSelected) {
        _selectedPositions.remove(position);
      } else {
        _selectedPositions.add(position);
      }
    });
  }

  void _confirmAnswer() {
    final answer = List<GridPosition>.from(_selectedPositions);

    widget.onTaskAnswered(widget.task.checkAnswer(answer));
  }

  TaskAnswerState _getPositionState(GridPosition position) {
    if (!widget.feedbackEnabled) {
      return TaskAnswerState.neutral;
    }

    final result = widget.result;

    if (result == null) {
      return TaskAnswerState.neutral;
    }

    final selectedAnswer = result.selectedAnswer;

    if (!_isMultiple) {
      if (selectedAnswer != null && selectedAnswer.contains(position)) {
        return result.state;
      }

      return TaskAnswerState.neutral;
    }

    final solution = result.solution?.value;

    if (solution != null && solution.contains(position)) {
      return TaskAnswerState.correct;
    }

    if (selectedAnswer != null && selectedAnswer.contains(position)) {
      return TaskAnswerState.incorrect;
    }

    return TaskAnswerState.neutral;
  }

  void _onTapUp(Offset point, _GridGeometry geometry) {
    if (_isAnswered) return;

    final (row, column) = geometry.cellAt(point);
    final position = GridPosition(row: row + 1, column: column + 1);

    _onPositionSelected(position, _selectedPositions.contains(position));
  }

  void _onDragStart(Offset point) {
    _dragOrigin = point;
    _dragStart = null;
    _dragActive = false;
  }

  void _onDragUpdate(Offset point, _GridGeometry geometry) {
    final origin = _dragOrigin;

    if (origin == null) return;

    // Рух замалий: це ще не перетягування.
    if (!_dragActive && (point - origin).distance < _dragThreshold) return;

    setState(() {
      if (!_dragActive) {
        _dragActive = true;

        final (row, column) = geometry.cellAt(origin);
        _dragStart = GridPosition(row: row + 1, column: column + 1);
      }

      // Нове перетягування замінює попереднє виділення.
      _selectedPositions
        ..clear()
        ..addAll(_lineTo(point, geometry));
    });
  }

  void _onDragEnd(_GridGeometry geometry) {
    final origin = _dragOrigin;

    // Рух не дійшов до порогу: це тап.
    if (!_dragActive && origin != null) {
      _onTapUp(origin, geometry);
    }

    _resetDrag();
  }

  void _resetDrag() {
    _dragOrigin = null;
    _dragStart = null;
    _dragActive = false;
  }

  /// Клітинки прямої від початку перетягування до точки пальця.
  List<GridPosition> _lineTo(Offset point, _GridGeometry geometry) {
    final start = _dragStart!;
    final startRow = start.row - 1;
    final startColumn = start.column - 1;

    // Вектор від центру початкової клітинки до пальця (в одиницях клітинок).
    final cell = geometry.toCellSpace(point);
    final dRow = cell.dy - startRow;
    final dColumn = cell.dx - startColumn;

    if (sqrt(dRow * dRow + dColumn * dColumn) < _deadZone) {
      return [start];
    }

    // Напрямок: найближчий кратний 45°.
    final k = (atan2(dRow, dColumn) / (pi / 4)).round();
    final (rowStep, columnStep) = _directions[(k + 8) % 8];

    // Довжина: проєкція пальця на напрямок, у межах сітки.
    var steps =
        ((dRow * rowStep + dColumn * columnStep) /
                (rowStep * rowStep + columnStep * columnStep))
            .round();

    steps = max(steps, 0);
    steps = min(
      steps,
      geometry.maxSteps(startRow, startColumn, rowStep, columnStep),
    );

    return [
      for (var i = 0; i <= steps; i++)
        GridPosition(
          row: startRow + rowStep * i + 1,
          column: startColumn + columnStep * i + 1,
        ),
    ];
  }
}

/// Геометрія сітки для перетворення позиції пальця на клітинку.
class _GridGeometry {
  const _GridGeometry({
    required this.rows,
    required this.columns,
    required this.cellSize,
    required this.spacing,
  });

  final int rows;
  final int columns;
  final double cellSize;
  final double spacing;

  double get pitch => cellSize + spacing;

  /// Клітинка під точкою (індекси з 0), обмежена межами сітки.
  (int, int) cellAt(Offset point) {
    final column = min(
      max(((point.dx + spacing / 2) / pitch).floor(), 0),
      columns - 1,
    );
    final row = min(
      max(((point.dy + spacing / 2) / pitch).floor(), 0),
      rows - 1,
    );

    return (row, column);
  }

  /// Точка в одиницях клітинок: (0, 0) це центр клітинки першого рядка й стовпця.
  Offset toCellSpace(Offset point) => Offset(
    (point.dx - cellSize / 2) / pitch,
    (point.dy - cellSize / 2) / pitch,
  );

  /// Скільки кроків у напрямку (rowStep, columnStep) від клітинки до краю сітки.
  int maxSteps(int row, int column, int rowStep, int columnStep) {
    // Нульовий крок по осі не обмежує довжину лінії.
    final unbounded = max(rows, columns);

    final byRow = rowStep == 0
        ? unbounded
        : (rowStep > 0 ? rows - 1 - row : row);

    final byColumn = columnStep == 0
        ? unbounded
        : (columnStep > 0 ? columns - 1 - column : column);

    return min(byRow, byColumn);
  }
}
