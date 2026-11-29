import 'package:school_tasks/features/learning/domain/composite_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_config.dart';
import 'package:school_tasks/features/learning/domain/evaluation/evaluation_criterion_type.dart';
import 'package:school_tasks/features/learning/domain/fixed_task_data_source.dart';
import 'package:school_tasks/features/learning/domain/interaction_layout.dart';
import 'package:school_tasks/features/learning/domain/prompt_layout.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_count_range.dart';
import 'package:school_tasks/features/learning/domain/task_data/selection_task_data.dart';
import 'package:school_tasks/features/learning/domain/task_data/task_data.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_content.dart';
import 'package:school_tasks/features/learning/domain/tasks/content/task_prompt.dart';
import 'package:school_tasks/features/learning/domain/tasks/learning_task_type.dart';
import 'package:school_tasks/features/learning/domain/tasks/task_order_mode.dart';
import 'package:school_tasks/features/learning/domain/topic.dart';
import 'package:school_tasks/features/learning/domain/topic_layout.dart';
import 'package:school_tasks/features/learning/domain/topic_progression_mode.dart';

final List<TaskData> selectionAllowEmptyAnswer = [
  SelectionTaskData(
    prompt: TaskPrompt(
      content: [TextContent('Познач усі фрукти. Їх може не бути.')],
    ),
    correctAnswers: [
      EmojiContent('🍎'),
      EmojiContent('🍌'),
      EmojiContent('🍐'),
      EmojiContent('🥝'),
    ],
    wrongAnswers: [
      EmojiContent('🚗'),
      EmojiContent('⚽'),
      EmojiContent('🏠'),
      EmojiContent('🦙'),
    ],
    countRange: SelectionCountRange(
      optionCount: 4,
      minCorrect: 0,
      maxCorrect: 4,
    ),
  ),
  SelectionTaskData(
    prompt: TaskPrompt(
      content: [TextContent('Познач усі приголосні. Їх може не бути.')],
    ),
    correctAnswers: [
      TextContent('М'),
      TextContent('Н'),
      TextContent('П'),
      TextContent('Р'),
    ],
    wrongAnswers: [
      TextContent('А'),
      TextContent('О'),
      TextContent('У'),
      TextContent('И'),
      TextContent('Е'),
    ],
    countRange: SelectionCountRange(
      optionCount: 4,
      minCorrect: 0,
      maxCorrect: 4,
    ),
  ),
];

abstract final class TopicSelectionAllowEmptyAnswer {
  static final Topic topic = Topic(
    id: 'selection_allow_empty_answer',
    taskTypeCounts: {LearningTaskType.slotAssembly: 1},
    taskOrderMode: TaskOrderMode.deterministic,
    dataSource: CompositeTaskDataSource([
      FixedTaskDataSource([...selectionAllowEmptyAnswer]),
    ]),
    help: 'Тестування position selection',
    evaluation: EvaluationConfig(
      weights: {EvaluationCriterionType.accuracy: 1},
    ),
    layout: TopicLayout(
      promptFlex: 1,
      interactionFlex: 2,
      prompt: PromptLayout(scrollable: false),
      interaction: InteractionLayout(scrollable: false),
    ),
    progressionMode: TopicProgressionMode.automaticWithFeedback,
    feedbackDuration: Duration(milliseconds: 1000),
  );
}
