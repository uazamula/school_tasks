import 'package:school_tasks/features/learning/data/fixed_task_data/fixed_data_position_selection.dart';
import 'package:school_tasks/features/learning/data/generation/generated_task_data_source.dart';
import 'package:school_tasks/features/learning/data/generation/grid_find_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/generation/hidden_word_task_data_generator.dart';
import 'package:school_tasks/features/learning/data/word_content/word_bank_data.dart';
import 'package:school_tasks/features/learning/domain/sources/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/sources/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/layout/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/layout/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/position_selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/target_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/interactions/selection_mode.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic/topic.dart';
import 'package:school_tasks/features/learning/domain/layout/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic/topic_progression_mode.dart';
import 'package:school_tasks/features/learning/domain/word_content/int_range.dart';
import 'package:school_tasks/features/learning/domain/word_content/picture_source.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_direction.dart';
import 'package:school_tasks/features/learning/domain/word_content/word_filter.dart';

abstract final class TopicPositionSelection {
  static final Topic topic = Topic(
    id: 'position_selection_generators',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      GeneratedTaskDataSource([
        HiddenWordTaskDataGenerator(
          bank: ukWordBank,
          taskCount: 2,
          rows: 5,
          columns: 6,
          directions: {WordDirection.right},
          filter: WordFilter(
            wordLength: IntRange(min: 2, max: 6),
            pictureSource: PictureSource.any,
            syllablePattern: 'м*',
          ),
          hintElement: HiddenWordHintElement.image,
          hintAudio: HiddenWordHintAudio.word,
          dragMode: PositionDragMode.line,
          printDiagnostics: false,
          targetHeight: 250,
          targetFrame: TargetFrame.cube,
        ),
        GridFindTaskDataGenerator(
          taskCount: 1,
          rows: 4,
          columns: 5,
          target: const EmojiContent('🍎'),
          distractors: GridFindTaskDataGenerator.emojis(['🍌', '🍊', '🍐']),
          minTargets: 3,
          maxTargets: 6,
        ),
        GridFindTaskDataGenerator(
          taskCount: 1,
          rows: 3,
          columns: 4,
          target: const TextContent('М'),
          distractors: GridFindTaskDataGenerator.letters(['Н', 'П', 'Л']),
          selectionMode: SelectionMode.single,
        ),
      ]),
      FixedTaskDataSource([...positionSelectionTasks]),
    ]),
    help: 'Тестування position selection',
    evaluation: EvaluationConfig(
      weights: {
        EvaluationCriterionType.accuracy: 1,
        EvaluationCriterionType.time: 0,
      },
    ),
    layout: TopicLayout(
      promptFlex: 1,
      interactionFlex: 1,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
  );
}
