import 'package:school_tasks/features/learning/domain/task_data/slot_assembly_ui_config.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/slot_assembly_interaction_mode.dart';

import 'slot_assembly_read_aloud.dart';

class SlotAssemblyTaskData<TOption> extends TaskData {
  const SlotAssemblyTaskData({
    required super.prompt,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.wrongAnswerCount,
    this.uiConfig = const SlotAssemblyUiConfig(),
    this.requiresSequentialSelection = true,
    this.interactionMode = const PressForSlotInteractionMode(),
    this.readAloud,
  });

  final List<TOption> correctAnswers;
  final List<TOption> wrongAnswers;
  final int wrongAnswerCount;

  final SlotAssemblyUiConfig uiConfig;
  final bool requiresSequentialSelection;
  final SlotAssemblyInteractionMode interactionMode;

  /// null: без озвучення по складанню.
  final SlotAssemblyReadAloud? readAloud;
}
