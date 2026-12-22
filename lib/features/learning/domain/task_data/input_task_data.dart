import '../math/rational.dart';
import '../tasks/input_mode.dart';
import '../tasks/solutions/tolerance_config.dart';
import 'task_data.dart';

class InputTaskData extends TaskData {
  const InputTaskData({
    required super.prompt,
    required this.correctAnswer,
    required this.inputMode,
    this.tolerance = const ExactToleranceConfig(),
  });

  final Rational correctAnswer;
  final InputMode inputMode;
  final ToleranceConfig tolerance;
}
